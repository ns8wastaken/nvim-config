-- Tracks how long you actively use Neovim.
--
-- Time only counts while you're active: each keypress/cursor move/scroll/etc. keeps you
-- "active" for `idle_timeout_s` seconds. Idle time, suspend and unfocused time don't count,
-- and it works without terminal focus events.
--
-- Data lives in stdpath("data")/usage/usage.json as { legacy = <secs>, days = { ["YYYY-MM-DD"] = <secs> } }.
-- Each instance keeps its unsaved seconds in memory and merges them into the file on flush,
-- so several instances running at once add up correctly.

local uv = vim.uv

local M = {
    config = {
        mode = "float",        -- "float" / "notify" / "print"
        timer_interval_s = 60, -- How often time is accounted for and saved to disk
        idle_timeout_s = 300,  -- Inactivity after which you count as idle
    },
}

local state = {
    data_dir = nil,
    data_file = nil,
    data = { legacy = 0, days = {} }, -- Last known on-disk data (all instances)
    pending = {},                     -- Seconds not yet written to disk, by day
    last_tick = 0,                    -- Up to when time has been accounted
    last_activity = 0,
    timer = nil,
}

-- =========================== Storage ===========================

local function read_file(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local content = f:read("*a")
    f:close()
    return content
end

local function load_data()
    local content = read_file(state.data_file)
    if content and #content > 0 then
        local ok, decoded = pcall(vim.json.decode, content)
        if ok and type(decoded) == "table" then
            decoded.legacy = tonumber(decoded.legacy) or 0
            decoded.days = type(decoded.days) == "table" and decoded.days or {}
            return decoded
        end
    end
    return { legacy = 0, days = {} }
end

-- Write atomically (tmp file + rename) so a crash or a second instance can't leave a half-written file
local function write_data(data)
    local tmp = state.data_file .. ".tmp." .. uv.os_getpid()
    local f = io.open(tmp, "w")
    if not f then return end
    f:write(vim.json.encode(data))
    f:close()
    os.rename(tmp, state.data_file)
end

-- One-time import of the old single-number `usage` file as the "legacy" total
local function migrate_old_format()
    if uv.fs_stat(state.data_file) then return end

    local old_total = tonumber((read_file(state.data_dir .. "/usage") or ""):match("%d+")) or 0
    write_data({ legacy = old_total, days = {} })
end

-- =========================== Tracking ===========================

local function today(t)
    return os.date("%Y-%m-%d", t)
end

--- Credit active time between the last tick and now
function M.account()
    local now = os.time()
    -- You're considered active until `idle_timeout_s` after your last activity
    local credited_until = math.min(now, state.last_activity + M.config.idle_timeout_s)
    local seconds = credited_until - state.last_tick

    if seconds > 0 then
        local day = today(credited_until)
        state.pending[day] = (state.pending[day] or 0) + seconds
    end
    state.last_tick = now
end

--- Merge pending seconds into the file on disk
function M.flush()
    if next(state.pending) == nil then
        state.data = load_data() -- Still pick up other instances' time
        return
    end

    local data = load_data()
    for day, seconds in pairs(state.pending) do
        data.days[day] = (data.days[day] or 0) + seconds
    end
    write_data(data)

    state.data = data
    state.pending = {}
end

local function on_activity()
    local now = os.time()
    if now - state.last_activity > M.config.idle_timeout_s then
        -- Coming back from idle: close out the old active period, start counting from now
        M.account()
        state.last_tick = now
    end
    state.last_activity = now
end

-- =========================== Stats ===========================

local function day_total(day)
    return (state.data.days[day] or 0) + (state.pending[day] or 0)
end

--- Sum of the last `n` days including today
local function last_days_total(n)
    local d = os.date("*t")
    local noon = os.time({ year = d.year, month = d.month, day = d.day, hour = 12 }) -- noon avoids DST edge cases
    local total = 0
    for i = 0, n - 1 do
        total = total + day_total(today(noon - i * 86400))
    end
    return total
end

local function all_time_total()
    local total = state.data.legacy
    for _, seconds in pairs(state.data.days) do
        total = total + seconds
    end
    for _, seconds in pairs(state.pending) do
        total = total + seconds
    end
    return total
end

function M.format_duration(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor(seconds % 3600 / 60)
    local s = seconds % 60
    if h > 0 then
        return string.format("%dh %02dm", h, m)
    elseif m > 0 then
        return string.format("%dm %02ds", m, s)
    end
    return string.format("%ds", s)
end

--- Stats as lines of text
function M.stats_lines()
    M.account()
    local rows = {
        { "Today",        day_total(today()) },
        { "Last 7 days",  last_days_total(7) },
        { "Last 30 days", last_days_total(30) },
        { "All time",     all_time_total() },
    }

    local lines = {}
    for _, row in ipairs(rows) do
        table.insert(lines, string.format(" %-13s %10s ", row[1], M.format_duration(row[2])))
    end
    return lines
end

-- =========================== Display ===========================

local function open_float()
    local lines = M.stats_lines()
    local width = vim.fn.strdisplaywidth(lines[1])
    local height = #lines

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    vim.api.nvim_buf_set_lines(buf, 0, -1, true, lines)
    vim.bo[buf].modifiable = false

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        row      = math.floor((vim.o.lines - height) / 2),
        col      = math.floor((vim.o.columns - width) / 2),
        width    = width,
        height   = height,
        style    = "minimal",
        border   = "rounded",
        title    = " Neovim usage ",
        title_pos = "center",
    })

    -- Hide cursor, restoring the exact previous state on close
    local saved_cursor_hl = vim.api.nvim_get_hl(0, { name = "Cursor" })
    local saved_guicursor = vim.o.guicursor
    vim.api.nvim_set_hl(0, "Cursor", vim.tbl_extend("force", saved_cursor_hl, { blend = 100 }))
    vim.o.guicursor = "a:Cursor/lCursor"

    -- Live-update every second
    local timer = uv.new_timer()
    timer:start(1000, 1000, vim.schedule_wrap(function()
        if not vim.api.nvim_buf_is_valid(buf) then return end
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, true, M.stats_lines())
        vim.bo[buf].modifiable = false
    end))

    local function close()
        if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
        end
    end

    for _, key in ipairs({ "q", "<Esc>" }) do
        vim.keymap.set("n", key, close, { buffer = buf, silent = true, nowait = true })
    end

    -- Close when focus leaves; clean up however the window got closed
    vim.api.nvim_create_autocmd("WinLeave", { buffer = buf, once = true, callback = close })
    vim.api.nvim_create_autocmd("WinClosed", {
        pattern = tostring(win),
        once = true,
        callback = function()
            timer:stop()
            timer:close()
            vim.api.nvim_set_hl(0, "Cursor", saved_cursor_hl)
            vim.o.guicursor = saved_guicursor
        end,
    })
end

function M.display_usage()
    M.flush() -- Include other instances' time

    if M.config.mode == "float" then
        open_float()
        return
    end

    local text = table.concat(vim.tbl_map(vim.trim, M.stats_lines()), "\n")
    if M.config.mode == "notify" then
        vim.notify(text, vim.log.levels.INFO, { title = "Neovim usage" })
    else
        print(text)
    end
end

-- =========================== Setup ===========================

function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", M.config, opts or {})

    state.data_dir = vim.fn.stdpath("data") .. "/usage"
    state.data_file = state.data_dir .. "/usage.json"
    vim.fn.mkdir(state.data_dir, "p")

    migrate_old_format()
    state.data = load_data()

    local now = os.time()
    state.last_tick = now
    state.last_activity = now -- Opening nvim counts as activity

    local group = vim.api.nvim_create_augroup("UsageTracking", { clear = true })

    vim.api.nvim_create_autocmd({
        "CursorMoved", "CursorMovedI", "InsertCharPre", "TextChanged", "TextChangedI",
        "ModeChanged", "CmdlineChanged", "WinScrolled", "FocusGained", "BufEnter",
    }, { group = group, callback = on_activity })

    -- Periodically account and save
    if state.timer then state.timer:close() end
    state.timer = uv.new_timer()
    local interval = M.config.timer_interval_s * 1000
    state.timer:start(interval, interval, vim.schedule_wrap(function()
        M.account()
        M.flush()
    end))

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        callback = function()
            state.timer:stop()
            state.timer:close()
            M.account()
            M.flush()
        end,
    })

    vim.api.nvim_create_user_command("Usage", M.display_usage, { desc = "Show Neovim usage stats" })
end

return M
