local map = require("config.util").map
local conform = require("conform")

-- Formatter binaries come from plugins.nix (runtimeDeps).
-- Languages not listed (rust, c/c++, ...) fall back to their LSP's formatter.
conform.setup({
    formatters_by_ft = {
        nix = { "alejandra" },
        lua = { "stylua" },
        python = { "ruff_format" },
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        svelte = { "prettierd" },
        html = { "prettierd" },
        css = { "prettierd" },
        json = { "prettierd" },
    },
    default_format_opts = {
        lsp_format = "fallback",
    },
    -- Formatting is manual (<Leader>fm). To format on save instead, uncomment:
    -- format_on_save = { timeout_ms = 500 },
})

map({ 'n', 'x' }, "<Leader>fm", function()
    conform.format({ async = true })
end, "Format buffer/selection")
