local map = require("config.util").map
local grug = require("grug-far")

grug.setup({})

-- Project-wide search & replace
map('n', "<Leader>sr", function() grug.open() end, "Search & replace")
map('n', "<Leader>sw", function()
    grug.open({ prefills = { search = vim.fn.expand("<cword>") } })
end, "Search & replace word under cursor")
map('x', "<Leader>sr", function() grug.with_visual_selection() end, "Search & replace selection")
