local util = require("config.util")

-- Persist whatever colorscheme gets picked (e.g. via <Leader>cs)
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("SaveColorscheme", { clear = true }),
    callback = util.save_colorscheme,
})

-- Make floating window borders rounded
vim.o.winborder = "rounded"

-- Set OS
local sysname = vim.uv.os_uname().sysname
vim.g.is_windows = sysname == "Windows_NT"
vim.g.is_linux   = sysname == "Linux"
vim.g.is_mac     = sysname == "Darwin"

-- Keep `shell` POSIX on unix so plugins using system()/:! work; fish is used in toggleterm instead
-- (set explicitly, since it defaults to $SHELL, which is fish)
vim.o.shell = vim.g.is_windows and "powershell -NoLogo" or "sh"

-- Set the <Leader> char
vim.g.mapleader = ','
