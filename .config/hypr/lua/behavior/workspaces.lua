--- Idempotent per-monitor workspace rules (IDs: mnt.id * 10 + i) and 20 workspace keybinds.
--- Uses per-load in-memory state (no /tmp sentinel, no print() output).
--- Lifecycle hooks (hl.on and load-time apply_all) are owned by lua/behavior/events.lua.
--- Dependencies: lua.vars, lua.lib.helpers, Hyprland global `hl`.
local vars = require("lua.vars")
local helpers = require("lua.lib.helpers")

local M = {}

-- Keyed by monitor name; recreated fresh on every hyprctl reload.
local applied_monitors = {}

-- Workspace rule management
function M.apply_for_monitor(mnt)
    if not mnt or not mnt.name or applied_monitors[mnt.name] then
        return
    end
    applied_monitors[mnt.name] = true

    local offset = mnt.id * vars.workspaces_per_monitor
    for i = 1, vars.workspaces_per_monitor do
        local ws_id = tostring(offset + i)
        local target_name = tostring(i)
        hl.workspace_rule({
            workspace = ws_id,
            monitor = mnt.name,
            default = (i == 1),
            default_name = target_name,
            persistent = true
        })
        -- CMonitor::onConnect pre-creates a monitor's initial workspace before monitor.added fires,
        -- so default_name is never applied retroactively to it.
        local existing = hl.get_workspace(ws_id)
        if existing and existing.name ~= target_name then
            hl.dispatch(hl.dsp.workspace.rename({
                workspace = ws_id,
                name = target_name
            }))
        end
    end
end

function M.clear_monitor(mnt)
    if mnt and mnt.name then
        applied_monitors[mnt.name] = nil
    end
end

function M.apply_all()
    for _, mnt in ipairs(hl.get_monitors()) do
        M.apply_for_monitor(mnt)
    end
end

-- Monitor-relative workspace keybinds (registered once; resolve active monitor live)
---@type BindSpec[]
local binds = {}

for i = 1, vars.workspaces_per_monitor do
    -- Workspace 10 maps to key "0".
    local key = tostring(i % 10)

    binds[#binds + 1] = {
        keys = vars.mod .. " + " .. key,
        description = "Focus workspace " .. i .. " on active monitor",
        action = function()
            local mnt = hl.get_active_monitor()
            if not mnt then
                return
            end
            hl.dispatch(hl.dsp.focus({
                workspace = (mnt.id * vars.workspaces_per_monitor) + i
            }))
        end
    }

    binds[#binds + 1] = {
        keys = vars.mod .. " + " .. vars.shift .. " + " .. key,
        description = "Move active window to workspace " .. i .. " on active monitor",
        action = function()
            local mnt = hl.get_active_monitor()
            if not mnt then
                return
            end
            hl.dispatch(hl.dsp.window.move({
                workspace = (mnt.id * vars.workspaces_per_monitor) + i,
                follow = true
            }))
        end
    }
end

helpers.register_binds(binds)

return M
