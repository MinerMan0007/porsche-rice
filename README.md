<div align="center">

# Porsche Retrowave

**A Hyprland + Quickshell desktop for Arch Linux with two worlds in one:<br>a neon racing dashboard and a living cyberpunk city.**

![Arch Linux](https://img.shields.io/badge/Arch_Linux-14141B?style=flat-square&logo=archlinux&logoColor=22D3F5)
![Hyprland 0.57](https://img.shields.io/badge/Hyprland-0.57-14141B?style=flat-square&labelColor=14141B&color=FF3CAC)
![Quickshell 0.3.2](https://img.shields.io/badge/Quickshell-0.3.2-14141B?style=flat-square&labelColor=14141B&color=9B5CFF)

![Porsche RetroWave theme](docs/preview.png)

[Install](#install) · [Themes](#themes) · [Shortcuts](#shortcuts) · [Customise](#customise) · [Troubleshooting](docs/TROUBLESHOOTING.md)

</div>

## Features

- **Two themes, two centrepieces.** Switching sweeps neon speed lines or a signal glitch across the screen, without restarting the shell.
- **One look everywhere.** A theme also colours the lock screen, window borders, kitty, Dolphin, Firefox and Spotify.
- **A sign-in screen to match.** SDDM shows the clock and the centrepiece where the desktop has them. Each key raises the revs or lights more floors.
- **A terminal in colour.** Commands light up as you type, with suggestions, a prompt that knows git, and file icons.
- **Complete shell.** Bar, launcher, control center, notifications, calendar, weather, screenshots, a system tray and a live list of your shortcuts.
- **Desktop widgets.** Clock, weather, music player with the cover in a ring that moves to the beat, and a network monitor.
- **A farewell.** Restart and shut down play a short scene in the style of the theme: the lights of a race start, or a city going dark. `Esc` cancels it.
- **Popups** for volume, brightness and the song that has just started.
- **Animated wallpaper** for each theme, from a video or an image.
- **Works without a GPU.** A lighter profile is chosen automatically, for example in a virtual machine.
- **Reversible.** The installer backs up the files it replaces and can restore them.

## Themes

### Porsche RetroWave

The preview above. A curved digital rev counter shows the CPU load over a retrowave road that speeds up as the load rises. Above 80% the edge pulses red and the panel trembles. Memory, disk, load and a CPU trace sit on either side. Play music and the rev counter dances to it. The weather is the one outside: rain and snow come towards you from the horizon, fog lies on it, and a wet road mirrors the neon.

### Night Harbor

A holographic skyline on the water. Four towers light up floor by floor with disk, memory, CPU and load, and the waves follow the volume of your music. The weather is the one outside: rain, snow, fog and lightning, with more lit windows at night.

![Night Harbor theme](docs/preview-night-harbor.png)

Where a CPU temperature sensor is found, both show the temperature instead of the load.

Switch in the control center (`Super`+`A`) or in a terminal:

```bash
~/.local/bin/porsche-theme set night-harbor
~/.local/bin/porsche-theme set porsche
```

The `porsche-*` commands are in `~/.local/bin`; add it to your `PATH` to leave that part out.

Dolphin changes the next time it starts. Spotify needs `spotify-launcher`, and must be started from the menu or with `porsche-spotify`; undo with `porsche-spotify restore`.

An open Firefox follows within a few seconds. This needs `porsche-firefox live`, which the installer runs; it asks for your password to add two small files to `/usr/lib/firefox`. Without it, Firefox shows a new theme the next time it starts, or after `porsche-firefox restart`, which reopens your tabs (private windows and half-written forms are lost). Websites keep their own colours. Undo with `porsche-firefox restore`. Firefox from Flatpak or Snap is not supported.

### Sign-in screen

If SDDM is installed, the installer gives it the look of the current theme, and it follows when you switch. Type and the rev counter climbs, or the towers light up; a wrong password sends the revs to zero or turns the lights off.

Choose the user, session and keyboard layout with the mouse, or with `Tab`, the arrow keys and `Enter`. Restart and shut down need a second press. Only the main monitor shows the controls.

```bash
~/.local/bin/porsche-login preview               # try it in a window
~/.local/bin/porsche-login preview night-harbor
~/.local/bin/porsche-login setup                 # install it
~/.local/bin/porsche-login restore               # bring back the one from before
```

The theme belongs to root; only its colours and wallpaper, in `/var/lib/porsche-rice`, belong to you. That is why switching themes does not ask for a password. Cannot sign in? See [Troubleshooting](docs/TROUBLESHOOTING.md).

### Terminal

New kitty windows use zsh. A command turns green when it exists and red when it does not, and the rest of a command you have used before appears in grey. Everything uses the theme's colours and changes with it.

| Keys or command | Action |
|---|---|
| `→` | Accept the grey suggestion |
| `Tab` | Choose files and options from a menu |
| `Ctrl` + `R` | Search the history |
| `↑` | Earlier commands that start the same |
| `ls` `ll` `la` `lt` | Files with icons; with details, hidden files, or as a tree |

Your login shell stays as it is, so aliases in `~/.bashrc` do not come along: put them in `~/.zshrc`, below the line the installer adds. To go back to bash in kitty, add `shell bash` at the end of `~/.config/kitty/kitty.conf`.

### Boot menu

Optional, for computers that start with GRUB. The wallpaper, colours and name of the current theme, with a ring of lights that counts down:

```bash
~/.local/bin/porsche-login boot      # asks for your password
~/.local/bin/porsche-login restore   # takes out both the sign-in screen and the boot menu
```

The pictures are drawn when you run it, for the size of your screen, so run it again after switching themes. Only one marked block is added to `/etc/default/grub`. The new menu is made in a temporary place first: if an entry would go missing, such as Windows, nothing changes and you are told why. The old menu is kept in `/boot/grub/grub.cfg.porsche-rice.bak`.

If GRUB is not installed, the command says so and does nothing. Other boot loaders, such as systemd-boot, are not supported.

## Install

You need Arch Linux and an AUR helper (`yay` or `paru`) for the animated wallpaper.

```bash
git clone https://github.com/MinerMan0007/porsche-rice.git
cd porsche-rice
./install.sh --dry-run   # see what will happen
./install.sh
```

Then:

1. [Install the wallpapers](docs/WALLPAPER.md). They are not included; until then a gradient is shown.
2. Log out and log back in.

| Option | |
|---|---|
| `--dry-run` | Show what would happen, change nothing |
| `--no-packages` | Install the configuration only |
| `--uninstall` | Restore the files you had before the first install |

<details>
<summary><b>What the installer changes</b></summary>

- Replaces `hypr/hyprland.lua`, `hypr/hyprlock.conf`, `hypr/porsche/`, `quickshell/` and `fastfetch/config.jsonc` in `~/.config`, after backing them up to `~/.local/share/porsche-rice/backups/`.
- Adds one line to `kitty.conf` and one to `.zshrc`.
- Puts the `porsche-*` commands in `~/.local/bin`.
- Sets the colours and icons of Dolphin.
- Adds a stylesheet to your default Firefox profile; bookmarks and extensions are not touched. Two files in `/usr/lib/firefox` let it change colours while open.
- If SDDM is installed, adds a theme to `/usr/share/sddm/themes` and chooses it in `/etc/sddm.conf.d/zz-porsche-rice.conf`. A `Current=` line in `/etc/sddm.conf` is changed too, and its old value kept for `--uninstall`.
- Leaves the boot menu alone, unless you run `porsche-login boot` yourself.
- Masks dunst, because only one program can receive notifications.
- Enables Bluetooth, audio and, if nothing else manages the network, NetworkManager.

Packages stay installed after `--uninstall`.

</details>

## Shortcuts

| Keys | Action |
|---|---|
| `Super` + `Space` | Launcher |
| `Super` + `A` | Control center |
| `Super` + `N` | Notifications |
| `Super` + `F5` / `F6` | Brightness down / up |
| `Super` + `Enter` | Terminal |
| `Super` + `E` | Files |
| `Super` + `C` | Close window |
| `Super` + `L` | Lock screen |
| `Super` + `W` | Animated wallpaper on/off |

[All shortcuts](docs/KEYBINDS.md), or click the keyboard button in the bar.

## Customise

These two files are never overwritten, so put your own changes there first:

| File | For |
|---|---|
| `~/.config/hypr/local.lua` | Monitors, keyboard layout, any Hyprland override |
| `~/.config/porsche-rice/wallpaper.conf` | Wallpaper of each theme |

Installing again replaces these, after a backup:

| What | Where |
|---|---|
| Terminal, workspaces, widgets, night light | `~/.config/quickshell/Config.qml` |
| Colours and radii | `~/.config/quickshell/themes/<id>.json`, then `porsche-theme apply` |
| Fonts, animation speed | `~/.config/quickshell/styles/Theme.qml` |

**Weather.** Click the weather in the bar to choose a city. Forecasts come from [open-meteo.com](https://open-meteo.com), at most once every 30 minutes per city. To turn it off, empty `weatherCities` in `Config.qml` and delete `~/.local/share/porsche-rice/weather.json`.

<details>
<summary><b>Add your own theme</b></summary>

1. Copy `config/quickshell/themes/night-harbor.json` to `<id>.json` in the same folder (lowercase letters, digits and dashes) and change it.
2. Run `./install.sh --no-packages`. The theme appears in the control center.
3. Give it a [wallpaper](docs/WALLPAPER.md).

It uses the racing dashboard in its own colours. To give it another centrepiece, add it to `visuals` in `config/quickshell/components/ThemeVisual.qml`.

</details>

<details>
<summary><b>Performance profiles</b></summary>

Blur, shadows and transparency need a GPU. Without one, a lighter profile is used: opaque panels, shorter animations, a 15 fps wallpaper and a centrepiece that moves only while the workspace is empty.

To override it, set `profile` to `"full"` or `"lite"` in `Config.qml`, and set blur yourself in `local.lua`:

```lua
hl.config({ decoration = { blur = { enabled = true }, shadow = { enabled = true } } })
```

</details>

<details>
<summary><b>Animations</b></summary>

Each theme moves in its own way: Porsche RetroWave launches windows and slides panels in from the edge, Night Harbor lets them materialise in place. Window motion is in `config/hypr/porsche/animations.lua`, the shell's in `config/quickshell/styles/Theme.qml`.

To reduce motion everywhere, use the desktop-wide setting, then log out and in:

```bash
gsettings set org.gnome.desktop.interface enable-animations false
```

For the shell alone, set `motion` to `"reduced"` in `Config.qml`.

</details>

<details>
<summary><b>Repository layout</b></summary>

```
install.sh              installer and uninstaller
packages.txt            repository packages; packages-aur.txt: mpvpaper only
bin/                    porsche-shell, porsche-theme, porsche-wallpaper, porsche-spotify, porsche-firefox, porsche-login
config/hypr/            hyprland.lua loads one file per concern from porsche/
config/firefox/         styles for the browser and its own pages
config/sddm/            sign-in screen
config/quickshell/
  shell.qml             entry point, shortcuts, IPC
  Config.qml            your settings
  components/           bar, widgets, panels; RacingDash.qml and NeonCity.qml are the centrepieces
  services/             audio, battery, network, notifications, system values
  styles/               Theme.qml and Icons.qml
  themes/               one file per theme
docs/                   shortcuts, wallpapers, troubleshooting
```

</details>

## Credits

Built with [Hyprland](https://hypr.land), [Quickshell](https://quickshell.org) and [mpvpaper](https://github.com/GhostNaN/mpvpaper). Wallpapers in the previews: [Porsche 911 Carrera RSR 1973 Retrowave](https://moewalls.com/vehicle/porsche-911-carrera-rsr-1973-retrowave-live-wallpaper/) and [Night Harbor](https://motionbgs.com/night-harbor-cyberpunk-2077).

A fan project, not affiliated with Porsche AG or CD Projekt Red.
