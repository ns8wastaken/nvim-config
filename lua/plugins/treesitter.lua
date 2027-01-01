-- Treesitter. Parsers are bundled from Nix (the `grammars` lists in plugins.nix),
-- nothing is installed at runtime.
require("nvim-treesitter").setup({})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
    callback = function()
        -- Enable treesitter highlighting; only use treesitter indent if a parser exists
        if pcall(vim.treesitter.start) then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})