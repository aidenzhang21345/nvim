return {
  { "mason-org/mason.nvim", opts = {} },
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "enter" },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
  { "mfussenegger/nvim-jdtls", ft = "java"},
}
