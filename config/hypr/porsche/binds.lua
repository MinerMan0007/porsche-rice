-- Full list: docs/KEYBINDS.md
-- The shortcuts viewer shows each description as "Category: Action".
local mod      = "SUPER"
local terminal = "kitty"
local run      = hl.dsp.exec_cmd
local function shell(name) return hl.dsp.global("quickshell:" .. name) end

-- Applications
hl.bind(mod .. " + Return",         run(terminal), { description = "Applications: Terminal" })
hl.bind(mod .. " + Q",              run(terminal), { description = "Applications: Terminal" })
hl.bind(mod .. " + SHIFT + Return", run(terminal .. " --class kitty-float"), { description = "Applications: Floating terminal" })
hl.bind(mod .. " + E",              run("dolphin"), { description = "Applications: Files" })

-- Shell
hl.bind(mod .. " + Space", shell("launcher"), { description = "Applications: Application launcher" })
hl.bind(mod .. " + R",     shell("launcher"), { description = "Applications: Application launcher" })
hl.bind(mod .. " + A",     shell("control"), { description = "System controls: Control center" })
hl.bind(mod .. " + N",     shell("notifications"), { description = "System controls: Notifications" })
hl.bind(mod .. " + W",     run("~/.local/bin/porsche-wallpaper toggle"), { description = "System controls: Animated wallpaper on/off" })
hl.bind(mod .. " + L",     run("hyprlock"), { description = "System controls: Lock screen" })
hl.bind(mod .. " + SHIFT + R", run("~/.local/bin/porsche-shell restart"), { description = "System controls: Restart the shell" })

-- Screenshots go to the clipboard
hl.bind("Print",         run("grim - | wl-copy && notify-send -a Screenshot 'Screen copied'"), { description = "Screenshots: Copy the screen" })
hl.bind("SHIFT + Print", run("area=$(slurp) && grim -g \"$area\" - | wl-copy && notify-send -a Screenshot 'Area copied'"), { description = "Screenshots: Copy a selected area" })

-- Windows
hl.bind(mod .. " + C", hl.dsp.window.close(), { description = "Window management: Close window" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen(), { description = "Window management: Fullscreen" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Window management: Toggle floating" })
hl.bind(mod .. " + P", hl.dsp.window.pseudo(), { description = "Window management: Toggle pseudotiling" })
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"), { description = "Window management: Toggle split direction" })
for _, d in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. d,         hl.dsp.focus({ direction = d }), { description = "Window management: Move focus" })
    hl.bind(mod .. " + SHIFT + " .. d, hl.dsp.window.move({ direction = d }), { description = "Window management: Move window" })
end
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Window management: Drag window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Window management: Resize window" })

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }), { description = "Workspaces: Go to workspace" })
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Workspaces: Send window to workspace" })
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: Next workspace" })
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: Previous workspace" })
hl.bind(mod .. " + S",          hl.dsp.workspace.toggle_special("magic"), { description = "Workspaces: Scratchpad" })
hl.bind(mod .. " + SHIFT + S",  hl.dsp.window.move({ workspace = "special:magic" }), { description = "Workspaces: Send window to scratchpad" })

-- Session
hl.bind(mod .. " + M", run("if uwsm check is-active >/dev/null 2>&1; then uwsm stop; else hyprctl dispatch 'hl.dsp.exit()'; fi"), { description = "System controls: Log out" })

-- Media and hardware keys
local function held(text) return { locked = true, repeating = true, description = text } end
local function once(text) return { locked = true, description = text } end
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held("System controls: Volume up"))
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held("System controls: Volume down"))
hl.bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), once("System controls: Mute"))
hl.bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), once("System controls: Mute microphone"))
-- The shell changes the backlight, or darkens the picture where there is none.
local brighter = run("qs ipc call shell brighter || brightnessctl -c backlight set 5%+")
local dimmer   = run("qs ipc call shell dimmer || brightnessctl -c backlight set 5%-")
hl.bind("XF86MonBrightnessUp",   brighter, held("System controls: Brightness up"))
hl.bind("XF86MonBrightnessDown", dimmer,   held("System controls: Brightness down"))
hl.bind(mod .. " + F6",          brighter, held("System controls: Brightness up"))
hl.bind(mod .. " + F5",          dimmer,   held("System controls: Brightness down"))
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), once("Other shortcuts: Play/pause"))
hl.bind("XF86AudioPause", run("playerctl play-pause"), once("Other shortcuts: Play/pause"))
hl.bind("XF86AudioNext",  run("playerctl next"), once("Other shortcuts: Next track"))
hl.bind("XF86AudioPrev",  run("playerctl previous"), once("Other shortcuts: Previous track"))
