local M = {}

--- Keymap with sane defaults (silent, optional description for which-key)
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param desc? string
function M.map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

---@param filename string
---@return string
function M.state_path(filename)
    return vim.fn.stdpath("state") .. "/" .. filename
end

--- Require every `lua/<module_dir>/*.lua` found on the runtimepath
---@param module_dir string e.g. "plugins"
function M.require_dir(module_dir)
    local fs_dir = module_dir:gsub("%.", "/")
    local files = vim.api.nvim_get_runtime_file("lua/" .. fs_dir .. "/*.lua", true)
    table.sort(files) -- deterministic load order

    for _, file in ipairs(files) do
        local name = vim.fn.fnamemodify(file, ":t:r")
        require(module_dir .. "." .. name)
    end
end

-- --- Colorscheme persistence ---
local colorscheme_file = M.state_path("colorscheme.txt")

function M.save_colorscheme()
    local f = io.open(colorscheme_file, "w")
    if f then
        f:write(vim.g.colors_name or "desert")
        f:close()
    end
end

function M.load_colorscheme()
    local f = io.open(colorscheme_file, "r")
    if f then
        local name = f:read("*l")
        f:close()
        if name and #name > 0 and pcall(vim.cmd.colorscheme, name) then
            return
        end
    end

    vim.cmd.colorscheme("desert") -- Fallback
end

return M
