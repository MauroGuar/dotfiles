local mainMod = "SUPER"

local M = {}

local function apply_workspace_rules(mnt)
    local offset = mnt.id * 10
    for i = 1, 10 do
        hl.workspace_rule({
            workspace = tostring(offset + i),
            monitor = mnt.name,
            default = (i == 1),
            default_name = tostring(i),
            persistent = true
        })
        print(string.format("ID: %s Name: %s Monitor: %s", tostring(offset + i), tostring(i), mnt.name))

    end
end

function M.setUpWorkspaces()
    -- Whatever's already enumerated at parse time
    for _, mnt in ipairs(hl.get_monitors()) do
        apply_workspace_rules(mnt)
    end

    -- Catch anything that finishes initializing (or gets plugged in) after that
    hl.on("monitor.added", apply_workspace_rules)

    -- Keybinds are monitor-agnostic (they resolve the active monitor live),
    -- so bind them exactly once -- not per monitor
    for i = 1, 10 do
        local key = i % 10

        hl.bind(mainMod .. " + " .. key, function()
            local mnt = hl.get_active_monitor()
            hl.dispatch(hl.dsp.focus({
                workspace = (mnt.id * 10) + i
            }))
        end)

        hl.bind(mainMod .. " + SHIFT + " .. key, function()
            local mnt = hl.get_active_monitor()
            hl.dispatch(hl.dsp.window.move({
                workspace = (mnt.id * 10) + i,
                follow = true
            }))
        end)
    end
end

local tmp_f = io.open("/tmp/tmp-hypr-workspaces-set", "r")
if tmp_f then
    M.setUpWorkspaces()
    tmp_f:close()
end

return M
