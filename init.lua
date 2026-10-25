require("config.lazy")
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("nvim-tree").setup()

if vim.fn.exists(":LspInfo") ~= 2 then
  vim.api.nvim_create_user_command("LspInfo", function()
    vim.cmd("checkhealth vim.lsp")
  end, { desc = "Show LSP status" })
end

if vim.fn.exists(":LspLog") ~= 2 then
  vim.api.nvim_create_user_command("LspLog", function()
    vim.cmd("tabnew " .. vim.fn.fnameescape(vim.lsp.log.get_filename()))
  end, { desc = "Open the LSP client log" })
end

if vim.fn.exists(":LspDebug") ~= 2 then
  vim.api.nvim_create_user_command("LspDebug", function()
    vim.lsp.log.set_level("debug")
    vim.notify("LSP debug logging enabled; reopen the Java file, then inspect :LspLog", vim.log.levels.INFO)
  end, { desc = "Enable detailed LSP logging" })
end

local git_bash = "C:/Program Files/Git/bin/bash.exe"

vim.api.nvim_create_user_command("Bash", function()
  vim.cmd.enew()
  vim.fn.termopen({ git_bash, "--login", "-i" })
  vim.cmd.startinsert()
end, {})

vim.opt.clipboard = "unnamedplus"

vim.opt.tabstop = 8 
vim.opt.shiftwidth = 4
vim.opt.number = true;
vim.opt.relativenumber = true

vim.diagnostic.config(
		{
				update_in_insert = true,
		}
)

vim.cmd.highlight({"Normal", "guibg=NONE"})
vim.cmd.highlight({"Normal", "ctermbg=NONE"})

vim.cmd.highlight({"NvimTreeNormal", "guibg=NONE"})
vim.cmd.highlight({"NvimTreeNormalNC", "ctermbg=NONE"})

vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "NONE" })
vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { bg = "NONE" })
vim.api.nvim_set_hl(0, "NvimTreeEndOfBuffer", { bg = "NONE" })
