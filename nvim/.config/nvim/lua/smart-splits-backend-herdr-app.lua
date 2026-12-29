-- Copied from: https://github.com/Luks17/dotfiles/blob/a1098f3d91b579a87816f55acebd6beb0c462627/config/nvim/lua/herdr_app.lua
-- Keep terminal addresses across calls; resolve the corresponding app pane at use time.
local M =
    { name = "smart-splits-backend-herdr-app", protocol_version = "3.0.0" }
local caller = vim.env.HC_TERMINAL_ID

local function call(args)
    local result = vim.system(args, { text = true, timeout = 5000 }):wait()
    if result.code ~= 0 then
        return nil, vim.trim(result.stderr or "")
    end
    if result.stdout == "" then
        return true
    end
    local ok, value = pcall(vim.json.decode, result.stdout)
    if ok then
        return value
    end
    return nil, result.stdout
end

local function command(name, args)
    return call { "herdr-app", "do", name, vim.json.encode(args) }
end

function M.current_pane_id()
    return caller
end

function M.detect()
    return caller ~= nil
        and vim.fn.executable "herdr-app" == 1
        and vim.fn.executable "hc" == 1
end

local function current_tab()
    local layout = call { "herdr-app", "ls" }
    for _, space in ipairs(layout and layout.spaces or {}) do
        for _, tab in ipairs(space.tabs) do
            for _, item in ipairs(tab.terminals) do
                if item.terminal == caller then
                    return tab, item.pane
                end
            end
        end
    end
end

function M.is_herdr_available()
    return M.detect() and current_tab() ~= nil
end

function M.panes()
    local tab = current_tab()
    if not tab then
        return {}
    end
    return vim.tbl_map(function(item)
        return {
            pane_id = item.terminal,
            tab_id = tab.id,
            terminal_title = item.name ~= vim.NIL and item.name or nil,
            agent = item.app ~= vim.NIL and item.app or nil,
        }
    end, tab.terminals)
end

local function input(id, text, mode)
    local function fail(message)
        vim.notify("Herdr input: " .. message, vim.log.levels.ERROR)
        return false
    end
    if text == "" or text:find "%c" then
        return fail "Expected a single line without control characters"
    end
    local term = call { "hc", "get", id }
    if not term or term.state ~= "live" or term.address ~= id then
        return fail "Terminal no longer available"
    end
    if mode == "test" then
        local fg = term.foreground
        local shells =
            { sh = true, bash = true, zsh = true, fish = true, dash = true }
        if type(fg) ~= "table" or fg.pid ~= term.pid or not shells[fg.name] then
            return fail "Test pane is busy; wait for its shell"
        end
        text = text .. "\r"
    end

    -- hc send submits drafts. Attach at the existing size and wait for Core's
    -- first screen reset, after the color probe, before typing and detaching.
    local tail, sent = "", false
    local job = vim.fn.jobstart({ "hc", "attach", id }, {
        pty = true,
        width = term.cols,
        height = term.rows,
        on_stdout = function(channel, lines)
            if sent then
                return
            end
            local chunk = tail .. table.concat(lines, "\n")
            tail = chunk:sub(-3)
            if chunk:find("\27[!p", 1, true) then
                sent = true
                vim.fn.chansend(channel, text .. "\28") -- Ctrl+\ detaches hc
            end
        end,
    })
    if job <= 0 then
        return fail "Could not start hc attach"
    end
    local status = vim.fn.jobwait({ job }, 4000)[1]
    if status < 0 then
        sent = true -- Ignore any pending output during shutdown.
        vim.fn.jobstop(job)
        return fail "hc attach timed out or was interrupted"
    end
    if status ~= 0 or not sent then
        return fail "hc attach failed"
    end
    return true
end

function M.pane_send_text(id, text)
    if id == caller then
        return false
    end
    for _, pane in ipairs(M.panes()) do
        if pane.pane_id == id then
            return input(id, text, "append")
        end
    end
    return false
end

function M.run_test(id, cmd)
    local tab, pane = current_tab()
    if not tab then
        vim.notify("Cannot locate Neovim in Herdr App", vim.log.levels.ERROR)
        return id
    end
    local cwd = vim.fn.getcwd()
    for _, item in ipairs(tab.terminals) do
        if item.terminal == id and id ~= caller then
            input(id, "cd " .. vim.fn.shellescape(cwd) .. " && " .. cmd, "test")
            return id
        end
    end
    -- Start the first test directly, avoiding any race with interactive shell startup.
    local result, err = command("pane.split", {
        pane = pane,
        direction = "right",
        argv = {
            "sh",
            "-c",
            'cd "$1" && "$SHELL" -c "$2"; exec "$SHELL"',
            "vim-test",
            cwd,
            cmd,
        },
    })
    if not result or not result.terminal then
        vim.notify(
            "Herdr test split failed: " .. (err or "missing terminal"),
            vim.log.levels.ERROR
        )
        return
    end
    return result.terminal
end

-- smart-splits calls these only at the edge of Neovim's own windows.
function M.move(direction)
    local before = call { "herdr-app", "status" }
    if not before or before.focused_pane ~= select(2, current_tab()) then
        return false
    end
    if not command("pane.go", { direction = direction }) then
        return false
    end
    local after = call { "herdr-app", "status" }
    return after ~= nil and after.focused_pane ~= before.focused_pane
end

function M.resize(direction, opts)
    local _, pane = current_tab()
    if not pane then
        return false
    end
    local vertical = direction == "up" or direction == "down"
    local px = (opts and opts.amount or 3) * (vertical and 18 or 9)
    return command(
        "pane.resize",
        { pane = pane, direction = direction, px = px }
    ) ~= nil
end

return M
