require("toggleterm").setup({
    open_mapping = [[<Leader>t]],
    direction = "float", -- 'vertical', 'horizontal', 'float', 'tab'
    -- Interactive shell only; vim.o.shell stays POSIX for plugins
    shell = vim.g.is_windows and "powershell -NoLogo" or "fish",

    float_opts = {
        border = "curved"
    }
})
