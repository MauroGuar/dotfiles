local workspaces = require("modules.workspaces")

hl.on("hyprland.start", function()
    hl.timer(workspaces.setUpWorkspaces, {
        timeout = 200,
        type = "oneshot"
    })
    local f = io.open("/tmp/tmp-hypr-workspaces-set", "w")
    if f then
        f:close()
    end
end)
