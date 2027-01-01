local wk = require("which-key")

wk.setup({
    preset = "helix",
})

-- Group names for <Leader> prefixes
wk.add({
    { "<Leader>c", group = "compile / colors" },
    { "<Leader>f", group = "find / format" },
    { "<Leader>h", group = "git hunks" },
    { "<Leader>s", group = "search & replace" },
    { "ga", group = "text case" },
    { "ge", group = "text case (operator)" },
})
