--- Shared helpers for UWSM-managed app launches and documented batch keybind registration.
--- Use helpers.app() / helpers.exec_app() for GUI apps so UWSM places them in systemd app units;
--- keep lightweight CLI controls and shell pipelines on raw hl.dsp.exec_cmd().
--- register_binds() enforces a non-empty action-only description on every keybind.
--- Runtime dependency: Hyprland global `hl` (accessed only when functions are invoked).

---@class BindSpec
---@field keys string Key chord passed to hl.bind() (e.g. "SUPER + Return")
---@field action HL.Dispatcher|fun(): any Hyprland dispatcher table or Lua callback
---@field description string Mandatory action-only description (never repeat keys)
---@field flags? HL.BindOptions Optional bind flags (locked, repeating, mouse, etc.)

local helpers = {}

---@param cmd string
---@return HL.Dispatcher
function helpers.app(cmd)
    return hl.dsp.exec_cmd("uwsm-app -- " .. cmd)
end

---@param cmd string
function helpers.exec_app(cmd)
    hl.exec_cmd("uwsm-app -- " .. cmd)
end

---@param binds BindSpec[]
function helpers.register_binds(binds)
    for i, entry in ipairs(binds) do
        assert(
            type(entry.description) == "string" and entry.description ~= "",
            ("Bind #%d (%s) is missing a non-empty description"):format(i, tostring(entry.keys))
        )

        -- Shallow-copy flags so merging description does not mutate the caller's table.
        ---@type HL.BindOptions
        local opts = {}
        if entry.flags then
            for k, v in pairs(entry.flags) do
                opts[k] = v
            end
        end
        opts.description = entry.description

        hl.bind(entry.keys, entry.action, opts)
    end
end

return helpers
