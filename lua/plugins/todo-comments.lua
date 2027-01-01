local map = require("config.util").map
local todo = require("todo-comments")

todo.setup({})

map('n', "]t", todo.jump_next, "Next todo comment")
map('n', "[t", todo.jump_prev, "Previous todo comment")
