# Porsche Retrowave

A Hyprland + Quickshell desktop for Arch Linux, built around the 1973 Porsche 911 Carrera RSR retrowave wallpaper. System values are shown on a five-dial cluster modelled on the classic 911 dashboard.

![Preview](docs/preview.png)

Written for Hyprland 0.57 (Lua configuration) and Quickshell 0.3.2.

## Install

```bash
./install.sh --dry-run   # see what will happen
./install.sh
```

Then [install the wallpaper](docs/WALLPAPER.md), log out and log back in.

The installer replaces `hypr/hyprland.lua`, `hypr/hyprlock.conf`, `quickshell/` and `fastfetch/config.jsonc` after backing them up to `~/.local/share/porsche-rice/backups/`. It adds one `include` line to `kitty.conf` and masks dunst, because only one program can receive notifications.

`./install.sh --uninstall` restores the files you had before the first install.

## Customise

| What | Where |
|---|---|
| Monitors, keyboard layout, any Hyprland override | `~/.config/hypr/local.lua` (never overwritten) |
| Terminal, workspaces, widgets, night light, weather | `~/.config/quickshell/Config.qml` |
| Wallpaper (video or image) | `~/.config/porsche-rice/wallpaper.conf` (never overwritten) |
| Colours, fonts, radii, animation speed | `~/.config/quickshell/styles/Theme.qml` |

Weather is off until you set coordinates in `Config.qml`. It then asks open-meteo.com for the forecast every 30 minutes.

## Performance profiles

Blur, shadows and transparency need a GPU. Without one, such as in a virtual machine, a lighter profile is chosen automatically: opaque panels, shorter animations and a 15 fps wallpaper.

To override it, set `profile` to `"full"` or `"lite"` in `Config.qml`, and set blur yourself in `local.lua`:

```lua
hl.config({ decoration = { blur = { enabled = true }, shadow = { enabled = true } } })
```

## Layout

```
config/hypr/            hyprland.lua loads one file per concern from porsche/
config/quickshell/
  shell.qml             entry point, shortcuts, IPC
  Config.qml            your settings (QML type names must start with a capital)
  components/           bar, widgets, panels and their building blocks
  services/             audio, battery, network, notifications, system values
  styles/               Theme.qml and Icons.qml
bin/                    porsche-wallpaper and porsche-shell
packages.txt            repository packages; packages-aur.txt: mpvpaper only
```

See also: [keyboard shortcuts](docs/KEYBINDS.md), [troubleshooting](docs/TROUBLESHOOTING.md).
