-- Full list: docs/KEYBINDS.md
local mod      = "SUPER"
local terminal = "kitty"
local run      = hl.dsp.exec_cmd
local function shell(name) return hl.dsp.global("quickshell:" .. name) end

-- Applications
hl.bind(mod .. " + Return",         run(terminal))
hl.bind(mod .. " + Q",              run(terminal))
hl.bind(mod .. " + SHIFT + Return", run(terminal .. " --class kitty-float"))
hl.bind(mod .. " + E",              run("dolphin"))

-- Shell
hl.bind(mod .. " + Space", shell("launcher"))
hl.bind(mod .. " + R",     shell("launcher"))
hl.bind(mod .. " + A",     shell("control"))
hl.bind(mod .. " + N",     shell("notifications"))
hl.bind(mod .. " + W",     run("~/.local/bin/porsche-wallpaper toggle"))
hl.bind(mod .. " + L",     run("hyprlock"))
hl.bind(mod .. " + SHIFT + R", run("~/.local/bin/porsche-shell restart"))

-- Screenshots go to the clipboard
hl.bind("Print",         run("grim - | wl-copy && notify-send -a Screenshot 'Screen copied'"))
hl.bind("SHIFT + Print", run("area=$(slurp) && grim -g \"$area\" - | wl-copy && notify-send -a Screenshot 'Area copied'"))

-- Windows
hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
for _, d in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. d,         hl.dsp.focus({ direction = d }))
    hl.bind(mod .. " + SHIFT + " .. d, hl.dsp.window.move({ direction = d }))
end
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + S",          hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S",  hl.dsp.window.move({ workspace = "special:magic" }))

-- Session
hl.bind(mod .. " + M", run("if uwsm check is-active >/dev/null 2>&1; then uwsm stop; else hyprctl dispatch 'hl.dsp.exit()'; fi"))

-- Media and hardware keys
local held = { locked = true, repeating = true }
local once = { locked = true }
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), once)
hl.bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), once)
hl.bind("XF86MonBrightnessUp",   run("brightnessctl -c backlight set 5%+"), held)
hl.bind("XF86MonBrightnessDown", run("brightnessctl -c backlight set 5%-"), held)
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), once)
hl.bind("XF86AudioPause", run("playerctl play-pause"), once)
hl.bind("XF86AudioNext",  run("playerctl next"), once)
hl.bind("XF86AudioPrev",  run("playerctl previous"), once)
