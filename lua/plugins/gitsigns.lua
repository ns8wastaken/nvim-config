local map = require("config.util").map
local gitsigns = require("gitsigns")

gitsigns.setup({})

map('n', "]h", function() gitsigns.nav_hunk("next") end, "Next git hunk")
map('n', "[h", function() gitsigns.nav_hunk("prev") end, "Prev git hunk")
map('n', "<Leader>hp", gitsigns.preview_hunk, "Preview hunk")
map('n', "<Leader>hs", gitsigns.stage_hunk, "Stage/unstage hunk")
map('n', "<Leader>hr", gitsigns.reset_hunk, "Reset hunk")
map('n', "<Leader>hb", gitsigns.blame_line, "Blame line")
