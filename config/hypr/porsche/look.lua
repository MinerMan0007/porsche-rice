local gpu = require("porsche.profile").gpu

hl.config({
    general = {
        gaps_in          = 6,
        gaps_out         = 12,
        border_size      = 2,
        resize_on_border = true,
        layout           = "dwindle",
        col = {
            active_border   = { colors = { "rgba(ff3158ee)", "rgba(ff3cacee)", "rgba(9b5cffee)" }, angle = 45 },
            inactive_border = "rgba(1d1b27cc)",
        },
    },
    decoration = {
        rounding         = 16,
        rounding_power   = 2.4,
        active_opacity   = 1.0,
        inactive_opacity = gpu and 0.94 or 1.0,
        shadow = {
            enabled        = gpu,
            range          = 26,
            render_power   = 3,
            color          = "rgba(ff315833)",
            color_inactive = "rgba(00000066)",
        },
        -- A thin neon glow around the focused window
        glow = {
            enabled        = true,
            range          = gpu and 14 or 8,
            render_power   = 3,
            color          = "rgba(ff3cac55)",
            color_inactive = "rgba(ff3cac00)",
        },
        blur = {
            enabled  = gpu,
            size     = 8,
            passes   = 3,
            noise    = 0.02,
            contrast = 1.0,
            vibrancy = 0.22,
            popups   = true,
        },
    },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = "rgba(09090dff)",
        focus_on_activate        = true,
    },
})

-- Colours of the chosen theme (written by porsche-theme); the ones above are the default.
pcall(dofile, (os.getenv("XDG_DATA_HOME") or os.getenv("HOME") .. "/.local/share") .. "/porsche-rice/theme/hypr.lua")

-- Dynamic gaps: a lone tiled window gets tighter gaps.
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 8, gaps_in = 0 })
