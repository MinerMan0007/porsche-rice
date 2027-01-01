# Troubleshooting

**The bar or widgets are missing.** Run `qs` in a terminal and read the first error. `porsche-shell log` shows the log of a running shell.

**“Quickshell was built against Qt …”** The Arch package has not been rebuilt for your Qt version yet. It usually works. If the shell crashes, run `sudo pacman -Syu`; a rebuilt package normally follows within days.

**Hyprland shows a red error bar.** Run `Hyprland --verify-config`. It names the file and line.

**Everything is too large or too small.** Change `scale` in `~/.config/hypr/local.lua`. `hyprctl monitors` lists the available modes.

**The wallpaper does not play.** Run `porsche-wallpaper status`. If it says stopped, play the file directly to see the error: `mpvpaper ALL ~/.local/share/porsche-rice/wallpaper.mp4`.

**High CPU use in a virtual machine.** The CPU is drawing everything. Turn the wallpaper off with `Super`+`W`; it is by far the largest cost.

**No notifications.** Another daemon may own the service. `busctl --user status org.freedesktop.Notifications` shows which one. Stop it, then press `Super`+`Shift`+`R`.

**A control is missing.** Battery, temperature and microphone only appear when the hardware exists. Bluetooth says “No adapter” without one; otherwise check `systemctl status bluetooth`.

**Night light does nothing.** Run `hyprsunset -t 4200` in a terminal to see the error.

**You cannot sign in.** Press `Ctrl`+`Alt`+`F3`, log in there with your name and password, then run:

```bash
~/.local/bin/porsche-login restore
sudo systemctl restart sddm
```

The first command brings back the sign-in screen from before, the second shows it. If your password is refused there too, the theme is not the cause: after three wrong passwords Arch locks the account for ten minutes. Log in as root and run `faillock --user <name> --reset`.

**The sign-in screen is plain white or shows an error.** SDDM could not load the theme and uses its own, which still works. Run `porsche-login preview` to look at the theme, and `porsche-login setup` to install it again.

**The sign-in screen has other proportions than the desktop.** SDDM chooses its own resolution, in a virtual machine often 1024x768. Everything scales with it.

**The boot menu looks wrong or has text only.** Entries still work: choose with the arrow keys and `Enter`. If the sizes are off, GRUB uses another resolution than expected. Set it in `/etc/default/grub`, for example `GRUB_GFXMODE=1920x1080,auto`, and run `porsche-login boot` again. `porsche-login restore` brings back the old menu.

**`porsche-login boot` says an entry would be missing.** The menu in use has an entry that GRUB no longer makes by itself, often Windows. For Windows, install `os-prober`, set `GRUB_DISABLE_OS_PROBER=false` in `/etc/default/grub`, and try again.

**Undo everything.** `./install.sh --uninstall`, then log out.
