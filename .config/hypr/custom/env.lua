-- ==========================================================
-- CUSTOM ENVIRONMENT VARIABLES FOR ASUS TUF (HYBRID AMD + RTX 3050)
-- ==========================================================
hl.env("qsConfig", "ii")

-- Keep AMD iGPU primary for desktop rendering while exposing NVIDIA dGPU as secondary
-- so physical HDMI-A-1 / DP-9 ports wired to RTX 3050 work on external TVs/monitors.
-- Use the `rtx <app>` Fish function for on-demand NVIDIA PRIME offload.
local function find_drm_card(vendor_hex)
    for i = 0, 3 do
        local f = io.open("/sys/class/drm/card" .. i .. "/device/vendor", "r")
        if f then
            local vendor = f:read("*l")
            f:close()
            if vendor and vendor:match(vendor_hex) then
                return "/dev/dri/card" .. i
            end
        end
    end
    return nil
end

local amd_card = find_drm_card("0x1002")
local nv_card = find_drm_card("0x10de")
if amd_card and nv_card then
    hl.env("AQ_DRM_DEVICES", amd_card .. ":" .. nv_card)
elseif amd_card then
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
