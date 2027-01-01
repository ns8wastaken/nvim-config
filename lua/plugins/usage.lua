require("usage").setup({
    mode = "float",         -- "float" / "notify" / "print"
    timer_interval_s = 120, -- How often time is saved to disk
    idle_timeout_s = 300,   -- Stop counting after 5 min without activity
})
