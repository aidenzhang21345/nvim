-- JDTLS opens library sources as jdt:// buffers; never start a second client there.
if vim.api.nvim_buf_get_name(0):match("^jdt://") then return end

local jdtls = require("jdtls")
-- Buildship passes its generated Gradle init script as a space-delimited
-- argument. Windows TEMP contains the username ("Aiden Zhang"), so it splits
-- that path and Gradle tries to load only C:\Users\Aiden. Give JDTLS a short
-- 8.3 TEMP path so generated init scripts have no spaces.
local jdtls_temp = vim.env.TEMP or vim.env.TMP
if not jdtls_temp then
  jdtls_temp = vim.fn.tempname():match("^(.*)[/\\]")
end
if jdtls_temp and jdtls_temp:find("%s") then
  local short_temp = vim.fn.system({
    "cmd.exe", "/d", "/c",
    'for %I in ("' .. jdtls_temp .. '") do @echo %~sI',
  })
  short_temp = vim.trim(short_temp)
  if vim.v.shell_error == 0 and short_temp ~= "" then
    jdtls_temp = short_temp
  end
end

local function existing_java(path)
  return path and path ~= "" and vim.uv.fs_stat(path .. "/bin/java.exe") ~= nil
end

local function first_java(paths)
  for _, path in ipairs(paths) do
    if existing_java(path) then return vim.fs.normalize(path) end
  end
end

-- WPILib installs its JDK under <install>/jdk. Prefer explicit environment
-- settings, then look for an installed WPILib version so this config works on
-- machines with different usernames and season numbers.
local wpilib_jdks = {}
local wpilib_roots = {}
local function add_path(paths, path)
  if path and path ~= "" then table.insert(paths, path) end
end
add_path(wpilib_roots, vim.env.WPILIB_HOME)
add_path(wpilib_roots, vim.env.USERPROFILE and (vim.env.USERPROFILE .. "/wpilib"))
add_path(wpilib_roots, vim.env.PUBLIC and (vim.env.PUBLIC .. "/wpilib"))
for _, base in ipairs(wpilib_roots) do
  if base and base ~= "" then
    table.insert(wpilib_jdks, base .. "/jdk")
    vim.list_extend(wpilib_jdks, vim.fn.glob(base .. "/*/jdk", false, true))
  end
end
table.sort(wpilib_jdks, function(a, b) return a > b end)

local project_candidates = {}
add_path(project_candidates, vim.env.WPILIB_JDK_HOME)
add_path(project_candidates, vim.env.JAVA_HOME)
vim.list_extend(project_candidates, wpilib_jdks)
local project_jdk = first_java(project_candidates)
-- Set JDTLS_JAVA_HOME when the editor runtime should differ from the project JDK.
local jdtls_candidates = {}
add_path(jdtls_candidates, vim.env.JDTLS_JAVA_HOME)
add_path(jdtls_candidates, vim.env.JAVA_HOME)
add_path(jdtls_candidates, project_jdk)
local jdtls_java_home = first_java(jdtls_candidates)
local jdtls_java = jdtls_java_home and (jdtls_java_home .. "/bin/java.exe")

local mason = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local launchers = vim.fn.glob(mason .. "/plugins/org.eclipse.equinox.launcher_*.jar", false, true)
local launcher = launchers[1]
if not jdtls_java or not vim.uv.fs_stat(jdtls_java) or not launcher then
  vim.notify("JDTLS prerequisites missing. Install Java 21+ and the Mason jdtls package; set JDTLS_JAVA_HOME if needed.", vim.log.levels.ERROR)
  return
end
if not existing_java(project_jdk) then
  vim.notify("Project JDK not found. Set JAVA_HOME or WPILIB_JDK_HOME, or install a JDK under WPILIB_HOME/<version>/jdk.", vim.log.levels.ERROR)
  return
end

local root = vim.fs.root(0, {
  "gradlew", "gradlew.bat", "mvnw", "mvnw.cmd", "pom.xml", "build.gradle",
  "build.gradle.kts", "settings.gradle", "settings.gradle.kts", ".git",
}) or vim.fn.getcwd()
root = vim.fs.normalize(root)
local workspace_name = vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 12)
local workspace = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", workspace_name)

local runtime_version = "17"
local release_file = project_jdk .. "/release"
if vim.fn.filereadable(release_file) == 1 then
  local release = table.concat(vim.fn.readfile(release_file), "\n")
  runtime_version = release:match('JAVA_VERSION="(%d+)') or runtime_version
end

local config = {
  cmd = {
    jdtls_java,
    "-Djava.io.tmpdir=" .. jdtls_temp,
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dosgi.checkConfiguration=true",
    "-Xms1G",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-jar", launcher,
    "-configuration", mason .. "/config_win",
    "-data", workspace,
  },
  root_dir = root,
  cmd_env = jdtls_temp and { TEMP = jdtls_temp, TMP = jdtls_temp } or nil,
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  init_options = { bundles = {} },
  settings = {
    java = {
      configuration = {
        runtimes = { { name = "JavaSE-" .. runtime_version, path = project_jdk, default = true } },
      },
      completion = {
        enabled = true,
        guessMethodArguments = true,
        importOrder = { "java", "javax", "com", "org" },
      },
      import = { gradle = { java = { home = project_jdk } } },
    },
  },
}

local client_id = jdtls.start_or_attach(config)
if not client_id then
  vim.notify("JDTLS failed to start; inspect :LspLog and :LspInfo", vim.log.levels.ERROR)
end

vim.keymap.set("n", "<leader>oi", jdtls.organize_imports, { buffer = true, desc = "Organize Java imports" })
