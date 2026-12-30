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

function M.detect()
    return caller ~= nil
        and vim.fn.executable "herdr-app" == 1
        and vim.fn.executable "hc" == 1
end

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
