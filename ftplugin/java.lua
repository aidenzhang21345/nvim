-- JDTLS opens library sources as jdt:// buffers; never start a second client there.
if vim.api.nvim_buf_get_name(0):match("^jdt://") then return end

local jdtls = require("jdtls")
local function existing_java(path)
  return path and path ~= "" and vim.uv.fs_stat(path .. "/bin/java.exe") ~= nil
end

-- Set JDTLS_JAVA_HOME to override the runtime used to launch JDTLS. It must be
-- newer than the project's Java toolchain (the Mason package may require 25+).
local jdtls_java_home = vim.env.JDTLS_JAVA_HOME or "C:/Program Files/Java/jdk-26.0.2"
local jdtls_java = jdtls_java_home .. "/bin/java.exe"
local project_jdk = vim.env.JAVA_HOME
if not existing_java(project_jdk) then project_jdk = "C:/Users/Public/wpilib/2026/jdk" end

local mason = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local jdtls_script = mason .. "/bin/jdtls"
local python = vim.fn.exepath("python")
if python == "" or not vim.uv.fs_stat(jdtls_java) or not vim.uv.fs_stat(jdtls_script) then
  vim.notify("JDTLS prerequisites missing. Check JDTLS_JAVA_HOME and the Mason jdtls install.", vim.log.levels.ERROR)
  return
end
if not existing_java(project_jdk) then
  vim.notify("Project JDK not found. Set JAVA_HOME or update the WPILib JDK path in ftplugin/java.lua.", vim.log.levels.ERROR)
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
  cmd = { python, jdtls_script, "--java-executable=" .. jdtls_java, "-data", workspace },
  root_dir = root,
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
