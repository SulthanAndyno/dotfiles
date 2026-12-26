-- ==========================================================
-- CUSTOM ENVIRONMENT VARIABLES FOR ASUS TUF (HYBRID AMD + RTX 3050)
-- ==========================================================
hl.env("qsConfig", "ii")

-- Keep desktop compositor/apps on AMD iGPU so RTX 3050 can sleep (D3cold).
-- Use the `rtx <app>` Fish function for on-demand NVIDIA PRIME offload.
-- Resolve AMD DRM node dynamically (/dev/dri/cardN has no ':' unlike by-path, which Aquamarine splits on ':').
local function find_amd_card()
    for i = 0, 3 do
        local f = io.open("/sys/class/drm/card" .. i .. "/device/vendor", "r")
        if f then
            local vendor = f:read("*l")
            f:close()
            if vendor and vendor:match("0x1002") then
                return "/dev/dri/card" .. i
            end
        end
    end
    return nil
end

local amd_card = find_amd_card()
if amd_card then
    hl.env("AQ_DRM_DEVICES", amd_card)
end
hl.env("LIBVA_DRIVER_NAME", "radeonsi")
hl.env("VDPAU_DRIVER", "radeonsi")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Wayland & Qt6 Standards
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
