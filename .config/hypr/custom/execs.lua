-- ==========================================================
-- CUSTOM AUTOSTART SERVICES
-- ==========================================================
hl.on("hyprland.start", function ()
    -- Quickshell ii & Super+Shift+B handle Bluetooth natively (~127 MB saved).
    -- Launch `blueman-manager` on demand when needed.
    hl.exec_cmd("bash $HOME/.config/hypr/scripts/ac_power_watcher.sh")
end)
