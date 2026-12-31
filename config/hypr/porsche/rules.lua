-- Windows
hl.window_rule({ name = "no-maximize-requests", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
-- Terminals open closer to full size, so typing can start at once
hl.window_rule({ name = "terminal-motion", match = { class = "^(kitty|kitty-float)$" }, animation = "popin 95%" })
-- The floating terminal (SUPER + SHIFT + Return)
hl.window_rule({ name = "floating-terminal", match = { class = "^(kitty-float)$" }, float = true, center = true, size = "1000 620" })
-- Small utilities and dialogs
hl.window_rule({
    name  = "floating-utilities",
    match = { class = "^(nm-connection-editor|org\\.pulseaudio\\.pavucontrol|pavucontrol|blueman-manager|org\\.kde\\.polkit-kde-authentication-agent-1)$" },
    float = true, center = true,
})
hl.window_rule({ name = "picture-in-picture", match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true, size = "480 270", move = "monitor_w-500 monitor_h-290" })
-- Slightly see-through, like the terminal; blurred when there is a GPU
hl.window_rule({ name = "spotify", match = { class = "^([Ss]potify)$" }, opacity = require("porsche.profile").gpu and "0.93" or "0.97" })
-- Do not lock the screen during fullscreen video or games
hl.window_rule({ name = "idle-inhibit", match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Shell surfaces: blur only where a panel is actually drawn
hl.layer_rule({ name = "porsche-blur", match = { namespace = "^porsche-.*" }, blur = true, ignore_alpha = 0.3 })
