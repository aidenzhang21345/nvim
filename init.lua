vim.cmd("filetype plugin indent on")
vim.cmd("syntax on")

require("config.lazy")
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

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

local git_bash = "C:/Program Files/Git/bin/bash.exe"

-- Opens git bash 
vim.api.nvim_create_user_command("B", function()
  vim.cmd.enew()
  vim.fn.jobstart({ git_bash, "--login", "-i" }, { term = true })
  vim.cmd.startinsert()
end, {})

-- Builds in wpilib projects, autosaves for spotless stuff
vim.api.nvim_create_user_command("Buildjava", function() 
    vim.cmd("B")
    vim.api.nvim_chan_send(vim.b.terminal_job_id, "./gradlew build\n")
    vim.cmd("wa")
end, {})

-- Deploy robot code in wpilib projects
vim.api.nvim_create_user_command("Deployjava", function()
    vim.cmd("B")
    vim.api.nvim_chan_send(vim.b.terminal_job_id, "./gradlew deploy\n")
    vim.cmd("wa")
end, {}
)

-- Runs currently opened racket file
vim.api.nvim_create_user_command("Runracket", function()
    vim.cmd("!racket " .. vim.fn.expand('%'))
end, {}
)

vim.api.nvim_create_user_command("Rename", function()
    vim.cmd("lua vim.lsp.buf.rename()")
end,{}
)

vim.api.nvim_create_user_command("CodeAction", function()
    vim.cmd("lua vim.lsp.buf.code_action()")
end,{}
)

vim.api.nvim_create_user_command("O", function ()
    vim.cmd("Oil")
end, {}
)

vim.keymap.set("i", "<C-c>", "<Esc>", {desc = "Exit insert mode indentical to Esc"})

vim.opt.clipboard = "unnamedplus"

vim.opt.tabstop = 8 
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.number = true;
vim.opt.relativenumber = true
vim.opt.termguicolors = true

vim.diagnostic.config(
		{
				update_in_insert = true,
		}
)

vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE", ctermbg = "NONE" })
vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE", ctermbg = "NONE" })
