-- ==========================================================
-- CUSTOM GENERAL OVERRIDES FOR ASUS TUF GAMING A15
-- ==========================================================

-- 144Hz Smooth Display & VRR
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = 1,
})

-- Safe TV/Projector HDMI defaults (1080p@60 8-bit sRGB, VRR off to avoid 4K/EDID TV handshake failures)
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "auto",
    scale    = 1,
    bitdepth = 8,
    cm       = "srgb",
    vrr      = 0,
})

-- Crisp 2px border, lighter 2-pass blur, and fullscreen-only VRR
hl.config({
    general = {
        border_size = 2,
    },
    decoration = {
        blur = {
            passes = 2,
        },
    },
    misc = {
        vrr = 2,
    },
    gestures = {
        workspace_swipe_distance = 350,
        workspace_swipe_cancel_ratio = 0.18,
        workspace_swipe_min_speed_to_force = 4,
        workspace_swipe_direction_lock = false,
    },
    input = {
        touchpad = {
            disable_while_typing = true,
        },
    },
})
