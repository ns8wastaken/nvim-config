-- General keymaps. Plugin-specific keymaps live next to their setup in lua/plugins/
local map = require("config.util").map

-- Save file
map('n', "<Leader>w", "<Cmd>w<CR>", "Save file")

-- Copy / paste
map('v', "<C-c>", '"+y', "Copy to clipboard")
map('i', "<C-v>", '<Esc>"+pa', "Paste from clipboard")
map('n', "<Leader>p", '"+p', "Paste from clipboard") -- not <C-v>, that's visual-block mode

-- Exit insert mode
map('i', "jk", "<Esc>")
map('i', "Jk", "<Esc>")
map('i', "jK", "<Esc>")
map('i', "JK", "<Esc>")

-- Put the rest of the line on a new line
map('n', "<A-o>", "mzi<CR><Esc>`z", "Split line at cursor")

-- Lsp stuff
map('n', "gd",        vim.lsp.buf.definition, "Go to definition")
map('n', "gD",        vim.lsp.buf.declaration, "Go to declaration")
map('n', "<C-k>",     vim.lsp.buf.signature_help, "Signature help")
map('n', "<Leader>e", vim.diagnostic.open_float, "Show diagnostic")
map('n', "<Leader>r", vim.lsp.buf.rename, "Rename symbol")

-- Lsp goto diagnostics (like the built-in ]d/[d, but also opens the float)
map('n', "]g", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
map('n', "[g", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Prev diagnostic")

map('n', "]e", function()
    vim.diagnostic.jump({ count = 1, float = true, severity = vim.diagnostic.severity.ERROR })
end, "Next error")

map('n', "[e", function()
    vim.diagnostic.jump({ count = -1, float = true, severity = vim.diagnostic.severity.ERROR })
end, "Prev error")
