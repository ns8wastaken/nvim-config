require("venv-selector").setup({
    search = {
        find_code_venvs = {
            command = "fd 'python$' ~/code/ --no-ignore --color never"
        }
    }
})

require("config.util").map("n", "<Leader>v", "<cmd>VenvSelect<cr>", "Select Python venv")