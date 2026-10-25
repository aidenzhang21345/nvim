return {
  {
    "neovim/nvim-lspconfig",
    opts = {
	servers = {
	    racket_langserver = {},
	}
    },
    config = function()
      vim.lsp.config("lua_ls", {})
      vim.lsp.enable("lua_ls")
    end,
  },
}
