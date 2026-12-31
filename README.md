# Porsche Retrowave

A Hyprland + Quickshell desktop for Arch Linux, built around the 1973 Porsche 911 Carrera RSR retrowave wallpaper. System values are shown on a centrepiece that changes with the theme: a racing dashboard for Porsche RetroWave, a neon city for Night Harbor.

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
| Terminal, workspaces, widgets, night light | `~/.config/quickshell/Config.qml` |
| Wallpaper (video or image) | `~/.config/porsche-rice/wallpaper.conf` (never overwritten) |
| Theme | Control center (`Super`+`A`), or `porsche-theme set <id>` |
| Colours and radii | `~/.config/quickshell/themes/<id>.json`, then `porsche-theme apply` |
| Fonts, animation speed | `~/.config/quickshell/styles/Theme.qml` |
| Weather city | Click the weather in the bar |

Weather comes from open-meteo.com, at most once every 30 minutes per city. To turn it off, empty `weatherCities` in `Config.qml` and delete `~/.local/share/porsche-rice/weather.json`.

### Themes

A theme sets the shell, wallpaper, lock screen, window borders, kitty, Spotify and Dolphin (from its next start). Spotify needs `spotify-launcher` and must be started from the menu or with `porsche-spotify`; undo with `porsche-spotify restore`. To add one, copy `config/quickshell/themes/night-harbor.json` to `<id>.json` (lowercase letters, digits and dashes), change it and run `./install.sh --no-packages`. It then appears in the control center. It uses the racing dashboard in its own colours; to give it another centrepiece, add it to `visuals` in `components/ThemeVisual.qml`. Give it a [wallpaper](docs/WALLPAPER.md); until then a gradient in its colours is shown.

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
  themes/               one file per theme
bin/                    porsche-wallpaper, porsche-shell, porsche-theme and porsche-spotify
packages.txt            repository packages; packages-aur.txt: mpvpaper only
```

See also: [keyboard shortcuts](docs/KEYBINDS.md), [troubleshooting](docs/TROUBLESHOOTING.md).
