-- Set options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.mouse = 'a'
vim.opt.cursorline = true
vim.opt.termguicolors = true
vim.opt.scrolloff = 4
vim.opt.splitbelow = true
vim.opt.signcolumn = "yes" -- Don't shift text when diagnostics/git signs appear
vim.opt.undofile = true    -- Persistent undo across sessions
vim.opt.updatetime = 250   -- Faster CursorHold (gitsigns, diagnostics)

-- Searching
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.wildignorecase = true

-- Code folding
vim.opt.foldlevel = 99
vim.opt.foldmethod = "indent"
