# Troubleshooting

**The bar or widgets are missing.** Run `qs` in a terminal and read the first error. `porsche-shell log` shows the log of a running shell.

**“Quickshell was built against Qt …”** The Arch package has not been rebuilt for your Qt version yet. It usually works. If the shell crashes, run `sudo pacman -Syu`; a rebuilt package normally follows within days.

**Hyprland shows a red error bar.** Run `Hyprland --verify-config`. It names the file and line.

**Everything is too large or too small.** Change `scale` in `~/.config/hypr/local.lua`. `hyprctl monitors` lists the available modes.

**The wallpaper does not play.** Run `porsche-wallpaper status`. If it says stopped, play the file directly to see the error: `mpvpaper ALL ~/.local/share/porsche-rice/wallpaper.mp4`.

**High CPU use in a virtual machine.** The CPU is drawing everything. Turn the wallpaper off with `Super`+`W`; it is by far the largest cost.

**No notifications.** Another daemon may own the service. `busctl --user status org.freedesktop.Notifications` shows which one. Stop it, then press `Super`+`Shift`+`R`.

**A control is missing.** Brightness, battery, temperature and microphone only appear when the hardware exists. Bluetooth says “No adapter” without one; otherwise check `systemctl status bluetooth`.

**Night light does nothing.** Run `hyprsunset -t 4200` in a terminal to see the error.

**Undo everything.** `./install.sh --uninstall`, then log out.
