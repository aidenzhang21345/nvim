return {
  {
    "neovim/nvim-lspconfig",
    dependencies = { "saghen/blink.cmp" },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      vim.diagnostic.config({
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "E",
            [vim.diagnostic.severity.WARN] = "W",
            [vim.diagnostic.severity.INFO] = "I",
            [vim.diagnostic.severity.HINT] = "H",
          },
        },
      })

      vim.lsp.config("lua_ls", { capabilities = capabilities })
      vim.lsp.enable("lua_ls")

      vim.lsp.config("racket_langserver", {
        cmd = { "racket", "--lib", "racket-langserver" },
        filetypes = { "racket", "scheme" },
        capabilities = capabilities,
      })
      vim.lsp.enable("racket_langserver")

      local group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          local opts = { buffer = event.buf, silent = true }
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gi", vim.lsp.buf.implementation, "Go to implementation")
          map("gr", vim.lsp.buf.references, "References")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("<leader>e", vim.diagnostic.open_float, "Line diagnostics")
          map("[d", vim.diagnostic.goto_prev, "Previous diagnostic")
          map("]d", vim.diagnostic.goto_next, "Next diagnostic")
          if client and client:supports_method("textDocument/formatting") then
            map("<leader>f", function()
              vim.lsp.buf.format({ bufnr = event.buf, timeout_ms = 5000 })
            end, "Format buffer")
          end
        end,
      })

      vim.api.nvim_create_user_command("LspRestart", function()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then
          vim.notify("No LSP client attached to this buffer", vim.log.levels.WARN)
          return
        end
        local event_buf = vim.api.nvim_get_current_buf()
        for _, client in ipairs(clients) do
          local name = client.name
          client:stop(true)
          if name == "jdtls" then
            vim.defer_fn(function()
              if vim.api.nvim_buf_is_valid(event_buf) then
                vim.api.nvim_buf_call(event_buf, function()
                  vim.cmd("runtime! ftplugin/java.lua")
                end)
              end
            end, 500)
          else
            vim.lsp.enable(name, false)
            vim.defer_fn(function() vim.lsp.enable(name, true) end, 500)
          end
        end
      end, { desc = "Restart LSP client(s) for this buffer" })
    end,
  },
  { "mason-org/mason.nvim", opts = {} },
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "enter" },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
  { "mfussenegger/nvim-jdtls", ft = "java" },
}
