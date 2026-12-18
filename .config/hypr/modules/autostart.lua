-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("ashell")
    hl.exec_cmd("swaybg -i /home/aquacion/Pictures/Wallpapers/purple-storm.jpg")
    hl.exec_cmd("copyq --start-server")
    hl.exec_cmd("dunst")
end)
