-- JDTLS serves decompiled/library sources through virtual jdt:// buffers.
-- They are opened by JDTLS itself and must not start another client.
if vim.api.nvim_buf_get_name(0):match("^jdt://") then
  return
end

local jdtls = require("jdtls")

-- JDTLS runtime (this Mason build requires Java 25+) and project JDK
local jdtls_java = "C:/Program Files/Java/jdk-26.0.2/bin/java.exe"
local project_jdk = "C:/Users/Public/wpilib/2026/jdk"

local mason = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local jdtls_script = mason .. "/bin/jdtls"
local python = vim.fn.exepath("python")

if python == "" or not vim.uv.fs_stat(jdtls_java) or not vim.uv.fs_stat(jdtls_script) then
  vim.notify("JDTLS, Python, or its Java 25+ runtime is missing. Check the paths in ftplugin/java.lua.", vim.log.levels.ERROR)
  return
end

local root = vim.fs.root(0, {
  "gradlew", "mvnw", "pom.xml", "build.gradle", "build.gradle.kts",
  "settings.gradle", "settings.gradle.kts", ".git",
}) or vim.fn.getcwd()
local workspace = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", vim.fs.basename(root))

local client_id = jdtls.start_or_attach({
  cmd = {
    python,
    jdtls_script,
    "--java-executable=" .. jdtls_java,
    "-data", workspace,
  },
  root_dir = root,
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  init_options = { bundles = {} },
  on_attach = function(_, bufnr)
    vim.notify("JDTLS attached", vim.log.levels.INFO)
  end,
  on_error = function(code)
    vim.schedule(function()
      vim.notify("JDTLS transport error " .. tostring(code) .. "; open :LspLog for details", vim.log.levels.ERROR)
    end)
  end,
  on_exit = function(code, signal)
    if code ~= 0 then
      vim.schedule(function()
        vim.notify(
          ("JDTLS exited with code %s and signal %s; open :LspLog for details"):format(tostring(code), tostring(signal)),
          vim.log.levels.ERROR
        )
      end)
    end
  end,
  settings = {
    java = {
      configuration = {
        runtimes = {
          { name = "JavaSE-17", path = project_jdk, default = true },
        },
      },
      completion = {
        enabled = true,
        guessMethodArguments = true,
        importOrder = { "java", "javax", "com", "org" },
      },
      import = {
        gradle = { java = { home = project_jdk } },
      },
    },
  },
})

if not client_id then
  vim.notify("JDTLS did not start for this Java buffer; check :set filetype? and :LspLog", vim.log.levels.ERROR)
end

-- Keymaps (only active in Java buffers)
local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, desc = desc })
end

map("gd", vim.lsp.buf.definition, "Go to definition")
map("<C-]>", vim.lsp.buf.definition, "Go to definition")
map("gi", vim.lsp.buf.implementation, "Go to implementation")
map("gr", vim.lsp.buf.references, "References")
map("<leader>oi", jdtls.organize_imports, "Organize imports")
