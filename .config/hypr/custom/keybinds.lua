-- ==========================================================
-- CUSTOM DEVELOPER KEYBINDS (High Ergonomics Daily Driver)
-- ==========================================================
local mainMod = "SUPER"

-- 1. TERMINAL & WORKSPACE ACCESS
hl.unbind("CTRL + T")
hl.bind("CTRL + T", hl.dsp.exec_cmd("kitty -1"))
hl.unbind("CTRL + ALT + T")
hl.bind("CTRL + ALT + T", hl.dsp.exec_cmd("kitty -1"))
hl.unbind(mainMod .. " + T")
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty -1"))
hl.unbind(mainMod .. " + ALT + T")
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/herdr_launch.sh"), { description = "Herdr TUI (Focus or Attach)" })
hl.unbind(mainMod .. " + ALT + P")
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd("bash -c 'out=$(/home/Shuu/.local/bin/herdr-park sleep-others 2>&1); notify-send -u low -t 2500 -i system-suspend-symbolic -a \"Herdr\" \"Park Idle agy Tabs\" \"$out\"'"), { description = "Herdr: Park Idle agy Tabs" })
hl.bind(mainMod .. " + Grave", hl.dsp.workspace.toggle_special("special"), { description = "Dropdown Scratchpad Terminal" })

-- 2. DAILY APPS
hl.unbind(mainMod .. " + E")
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("nautilus --new-window"))
hl.unbind(mainMod .. " + B")
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-browser"))
hl.unbind(mainMod .. " + O")
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/obsidian_launch.sh"), { description = "App: Obsidian (Focus or Launch)" })

-- 3. SCREENSHOTS (Quickshell Overlay: Super+Shift+S | Quick Slurp: Super+Alt+S | Fullscreen: Print)
hl.unbind(mainMod .. " + ALT + S")
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd("/home/Shuu/.config/hypr/scripts/screenshot.sh"), { description = "Quick Area Screenshot (slurp)" })
hl.unbind("Print")
hl.bind("Print", hl.dsp.exec_cmd("mkdir -p /home/Shuu/Pictures/Screenshots && file=\"/home/Shuu/Pictures/Screenshots/Screenshot_$(date +'%Y-%m-%d_%H-%M-%S').png\" && grim \"$file\" && wl-copy -t image/png < \"$file\" && notify-send -i \"$file\" -a 'Screenshot' 'Fullscreen Captured 📸' 'Disimpan ke Pictures/Screenshots & disalin ke clipboard'"), { locked = true, description = "Fullscreen Screenshot" })

-- 4. DEVELOPER DASHBOARDS & WIDGETS (FLOATING UI)
-- Lazygit / GitHub UI: SUPER + SHIFT + G
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/git_ui.sh"), { description = "Git/GitHub UI Dashboard" })
-- Lazydocker UI: SUPER + SHIFT + D
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/docker_ui.sh"), { description = "Docker UI Dashboard" })
-- Git Commits & Activity Widget: SUPER + SHIFT + C
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("kitty --class git_widget -e bash /home/Shuu/.config/hypr/scripts/git_commit_widget.sh"), { description = "Git Commits & Activity Widget" })
-- Localhost Port Killer & Opener: SUPER + SHIFT + K
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/port_manager.sh"), { description = "Localhost Port Killer & Opener" })

-- 5. WINDOW MANAGEMENT (ERGONOMIC FIXES)
-- Real window closing (No annoying popup on Alt+F4)
hl.unbind("ALT + F4")
hl.bind("ALT + F4", hl.dsp.window.close(), { description = "Window: Close" })
hl.bind(mainMod .. " + C", hl.dsp.window.close(), { description = "Window: Close" })
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Window: Close" })

-- Split orientation toggle (Vertical <-> Horizontal tiling for Code & Terminal)
hl.bind(mainMod .. " + Backslash", hl.dsp.layout("togglesplit"), { description = "Toggle split orientation" })
-- Smart Window Switcher (cross-workspace MRU): ALT + Tab
hl.bind("ALT + Tab", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/window_switcher.sh"), { description = "Smart Window Switcher" })

-- 6. HARDWARE & POWER PROFILES
-- Display / Screen Duplicate Menu (Windows-style Super+P): SUPER + P
hl.unbind(mainMod .. " + P")
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/display_mode.sh"), { description = "Display & Screen Duplicate Menu" })
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin(), { description = "Window: Pin" })
-- Power Mode Menu: SUPER + F8
hl.bind(mainMod .. " + F8", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/power_profile_menu.sh"), { description = "Power Mode Menu" })
-- Hardware & Fan Telemetry HUD: F9 langsung & SUPER + F9
hl.bind("F9", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/hw_stats.sh"), { description = "Check Temp & Fan Speed (F9)" })
hl.bind("XF86Display", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/hw_stats.sh"), { locked = true, description = "Check Temp & Fan Speed" })
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/hw_stats.sh"), { description = "Check Temp & Fan Speed" })
-- Instant OCR Snipping Tool: SUPER + SHIFT + T
hl.unbind(mainMod .. " + SHIFT + T")
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/ocr_snip.sh"), { description = "Instant OCR Snipping Tool" })
-- One-Tap Redmi Buds Bluetooth Toggle: SUPER + SHIFT + B
hl.unbind(mainMod .. " + SHIFT + B")
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/tws_toggle.sh"), { description = "Toggle Redmi Buds Bluetooth" })
-- Presentation DND, Night Light Eye-Care & Caffeine Keep-Awake
hl.bind(mainMod .. " + ALT + D", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/quick_modes.sh --dnd"), { description = "Toggle Presentation Do-Not-Disturb" })
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/quick_modes.sh --nightlight"), { description = "Toggle Night Light Eye-Care" })
hl.bind(mainMod .. " + ALT + K", hl.dsp.exec_cmd("bash /home/Shuu/.config/hypr/scripts/quick_modes.sh --caffeine"), { description = "Toggle Caffeine Keep Awake" })

-- 7. FROSTED POWER MENU OVERLAY (WLOGOUT)
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("wlogout -b 5 -c 0 -r 0 -m 0"), { description = "Frosted Glass Power Menu" })
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("wlogout -b 5 -c 0 -r 0 -m 0"), { description = "Frosted Glass Power Menu" })

-- 8. QUICK CONFIGURATION EDIT
hl.bind("CTRL + SUPER + ALT + Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), { description = "Edit user keybinds" })
