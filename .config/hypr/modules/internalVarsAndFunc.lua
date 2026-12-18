local M = {}

---**** VARIABLES ****---
M = {
    ---- MY PROGRAMS ----
    -- terminal = "wezterm-gui start",
    terminal = "ghostty",
    fileManager = "nemo",
    menu = "rofi -show drun",
    browser = "zen-browser",
    editorGui = "code --enable-features=UseOzonePlatform --ozone-platform=wayland"
}

---**** FUNCTIONS ****---
--- MONITOR HELPER FUNCTIONS ---
function M.findMonitorByName(name, monitors)
    monitors = monitors or hl.get_monitors()
    for i, mnt in ipairs(monitors) do
        if mnt.name == name then
            return mnt
        end
    end
end

function M.findMonitorByNameIdx(name, monitors)
    monitors = monitors or hl.get_monitors()
    for i, mnt in ipairs(monitors) do
        if mnt.name == name then
            return i
        end
    end
end

function M.getNextMonitor(activeMntName, monitors)
    monitors = monitors or hl.get_monitors()
    local mntsLen = #monitors
    local activeMntIdx = M.findMonitorByNameIdx(activeMntName, monitors)

    if activeMntIdx < mntsLen then
        return monitors[activeMntIdx + 1]
    else
        return monitors[1]
    end
end

function M.monitorsTableStr(monitors)
    local mntStr = ""
    for i, mnt in ipairs(monitors) do
        local s = string.format("%d: %s", i, mnt)
        mntStr = mntStr .. s .. "   "
    end
    return mntStr
end

return M
