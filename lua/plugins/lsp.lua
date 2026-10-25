return {
  {
    "neovim/nvim-lspconfig",
    opts = {
	servers = {
	    racket_langserver = {
		cmd = {"racket", "--lib", "racket-langserver"},
		filetypes = {"racket", "scheme"},
	    },
	}
    },
    config = function(_, opts)
      vim.lsp.config("racket_langserver", opts.servers.racket_langserver)
      vim.lsp.enable("racket_langserver")
      vim.lsp.config("lua_ls", {})
      vim.lsp.enable("lua_ls")
    end,
  },
}
