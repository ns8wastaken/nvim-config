local map = require("config.util").map

local layout_strats = require("telescope.pickers.layout_strategies")

layout_strats.horizontal_merged = function(picker, max_columns, max_lines, layout_config)
    local layout = layout_strats.horizontal(picker, max_columns, max_lines, layout_config)

    layout.prompt.title = ""
    layout.prompt.borderchars = { '─', '│', '─', '│', '╭', '╮', '╯', '╰' }

    layout.results.title = ""
    layout.results.borderchars = { '─', '│', '─', '│', '├', '┤', '╯', '╰' }
    layout.results.line = layout.results.line - 1
    layout.results.height = layout.results.height + 1

    return layout
end

local telescope = require("telescope")
local actions = require("telescope.actions")

telescope.setup({
    pickers = {
        colorscheme = {
            enable_preview = true
        },
    },

    defaults = {
        mappings = {
            i = {
                ["<Esc>"] = actions.close
            }
        },

        layout_strategy = "horizontal_merged",

        sorting_strategy = "ascending",

        layout_config = {
            prompt_position = "top",
            width = { padding = 0 },
            height = { padding = 0 },
        }
    },

    extensions = {
        file_browser = {
            -- theme = 'ivy',
            -- hijack_netrw = true, -- Disable netrw and use telescope-file-browser in its place
        }
    }
})

telescope.load_extension("file_browser")

-- Keymaps
local builtin = require("telescope.builtin")

map('n', "<Leader>ff", function()
    builtin.find_files({
        find_command = { "fd", "--hidden", "--no-require-git", "--type", "f" }
    })
end, "Find files")

map('n', "<Leader>fb", function()
    telescope.extensions.file_browser.file_browser({ grouped = true, hidden = true })
end, "File browser")

map('n', "<Leader>fg", builtin.live_grep, "Live grep")
map('n', "<Leader>of", builtin.oldfiles, "Recent files")
map('n', "<Leader>km", builtin.keymaps, "Keymaps")
map('n', "<Leader>cs", builtin.colorscheme, "Colorschemes")
