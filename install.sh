#!/usr/bin/env bash
# Porsche Retrowave installer for Arch Linux. Run as your normal user.
#   ./install.sh                full install
#   ./install.sh --no-packages  configuration only
#   ./install.sh --dry-run      show what would happen, change nothing
#   ./install.sh --uninstall    restore what was there before the first install
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
conf="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}/porsche-rice"
bin="$HOME/.local/bin"
zshrc="${ZDOTDIR:-$HOME}/.zshrc"
zshline="source \"${conf/#"$HOME"/\$HOME}/zsh/porsche.zsh\""
stamp="$(date +%Y%m%d-%H%M%S)"
backup="$data/backups/$stamp"
packages=1 dry=0 uninstall=0

for arg in "$@"; do
    case $arg in
        --no-packages) packages=0 ;;
        --dry-run) dry=1 ;;
        --uninstall) uninstall=1 ;;
        -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

info() { printf '\e[38;2;255;60;172m==>\e[0m %s\n' "$*"; }
warn() { printf '\e[38;2;255;49;88m==>\e[0m %s\n' "$*" >&2; }
run()  { if ((dry)); then printf '    would run: %s\n' "$*"; else "$@"; fi; }

[[ $EUID -ne 0 ]] || { warn "Run this as your normal user, not root."; exit 1; }
# shellcheck disable=SC1091
. /etc/os-release
[[ ${ID:-} == arch || " ${ID_LIKE:-} " == *" arch "* ]] || { warn "This installer supports Arch Linux only (found: ${ID:-unknown})."; exit 1; }

# What this rice owns: source in the repository -> destination.
sources=(config/hypr/porsche config/hypr/hyprlock.conf config/quickshell config/fastfetch/config.jsonc config/kitty/porsche.conf config/kitty/porsche-shell.py config/zsh/porsche.zsh config/zsh/starship.toml bin/porsche-wallpaper bin/porsche-shell bin/porsche-theme bin/porsche-spotify bin/porsche-firefox bin/porsche-login config/firefox config/sddm config/dolphin/PorscheRetrowave.colors config/dolphin/fonts.conf config/hypr/hyprland.lua)
targets=("$conf/hypr/porsche" "$conf/hypr/hyprlock.conf" "$conf/quickshell" "$conf/fastfetch/config.jsonc" "$conf/kitty/porsche.conf" "$conf/kitty/porsche-shell.py" "$conf/zsh/porsche.zsh" "$conf/zsh/porsche-starship.toml" "$bin/porsche-wallpaper" "$bin/porsche-shell" "$bin/porsche-theme" "$bin/porsche-spotify" "$bin/porsche-firefox" "$bin/porsche-login" "$data/firefox" "$data/sddm" "${data%/*}/color-schemes/PorscheRetrowave.colors" "$conf/fontconfig/conf.d/60-porsche-dolphin.conf" "$conf/hypr/hyprland.lua")

if ((uninstall)); then
    # The oldest backup holds the original files; later ones hold this rice.
    last=$(find "$data/backups" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | head -1)
    [[ -n $last ]] || { warn "No backup found in $data/backups"; exit 1; }
    info "Restoring $last"
    if [[ -x $bin/porsche-spotify ]]; then run "$bin/porsche-spotify" restore || warn "Spotify keeps its theme. Close it, then run: $root/bin/porsche-spotify restore"; fi
    if [[ -x $bin/porsche-firefox ]]; then run "$bin/porsche-firefox" restore || true; fi
    if [[ -x $bin/porsche-login ]]; then run "$bin/porsche-login" restore || warn "The sign-in screen or boot menu keeps its look. Run: $root/bin/porsche-login restore"; fi
    # Current files are moved aside, not deleted.
    for t in "${targets[@]}" "$conf/kitty/kitty.conf"; do
        rel=${t#"$HOME"/}
        if [[ -e $t ]]; then run mkdir -p "$data/removed/$stamp/$(dirname "$rel")"; run mv "$t" "$data/removed/$stamp/$rel"; fi
        if [[ -e $last/$rel ]]; then run mkdir -p "$(dirname "$t")"; run cp -a "$last/$rel" "$t"; fi
    done
    # .zshrc is yours: only our line is taken out.
    if grep -qxF "$zshline" "$zshrc" 2>/dev/null; then
        if ((dry)); then echo "    would remove from $zshrc: $zshline"; else
            rest=$(grep -vxF "$zshline" "$zshrc" || true)
            if [[ -n $rest ]]; then printf '%s\n' "$rest" >"$zshrc"; else rm "$zshrc"; fi
        fi
    fi
    if command -v kwriteconfig6 >/dev/null; then
        run kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme --delete
        run kwriteconfig6 --file dolphinrc --group Icons --key Theme --delete
    fi
    run rm -rf "${data%/*}/icons/Papirus-Porsche"
    if [[ -f $last/dunst-was-unmasked ]]; then run systemctl --user unmask dunst.service; fi
    # Set the used backups aside, so a later install starts a fresh set.
    run mv "$data/backups" "$data/backups-restored-$stamp"
    info "Done. Packages were left installed. Log out and back in."
    exit 0
fi

# --- Packages -----------------------------------------------------------------
if ((packages)); then
    mapfile -t wanted < <(grep -v '^#' "$root/packages.txt" | tr -s ' ' '\n' | grep .)
    mapfile -t missing < <(pacman -T "${wanted[@]}" || true)
    if ((${#missing[@]})); then
        info "Installing from the Arch repositories: ${missing[*]}"
        # -Syu, because installing against a stale system is unsupported on Arch.
        run sudo pacman -Syu --needed "${missing[@]}"
    else
        info "All repository packages are already installed."
    fi
    mapfile -t aur < <(pacman -T $(<"$root/packages-aur.txt") || true)
    if ((${#aur[@]})); then
        helper=$(command -v paru || command -v yay || true)
        if [[ -n $helper ]]; then
            info "Installing from the AUR with $(basename "$helper"): ${aur[*]}"
            run "$helper" -S --needed "${aur[@]}" || warn "AUR install failed; everything except the animated wallpaper still works."
        else
            warn "No AUR helper found. Build this yourself for the animated wallpaper: ${aur[*]}"
        fi
    fi
fi

# Written before hyprland.lua changes: Hyprland reloads as soon as it does.
# local.lua: created once, keeping the resolution and keyboard layout in use now.
local_lua="$conf/hypr/local.lua"
if [[ ! -e $local_lua ]]; then
    info "Creating hypr/local.lua for your own overrides"
    if ((!dry)); then
        mkdir -p "$conf/hypr"
        {
            echo "-- Your overrides. Loaded last; the installer never changes this file again."
            hyprctl monitors 2>/dev/null | awk '
                /^Monitor /  { name = $2 }
                /^\t[0-9]+x[0-9]+@/ { split($1, m, "@"); printf "hl.monitor({ output = \"%s\", mode = \"%s@%d\", position = \"%s\", scale = 1 })\n", name, m[1], m[2] + 0.5, $3 }' || true
            layout=$(hyprctl getoption input:kb_layout 2>/dev/null | sed -n 's/^str: //p' || true)   # fails outside Hyprland
            if [[ $layout =~ ^[a-z,]+$ ]]; then echo "hl.config({ input = { kb_layout = \"$layout\" } })"; fi
        } >"$local_lua"
    fi
fi

# wallpaper.conf holds your choice of wallpaper, so it is also created only once.
if [[ ! -e $conf/porsche-rice/wallpaper.conf ]]; then
    info "Creating porsche-rice/wallpaper.conf"
    run install -Dm644 "$root/config/porsche-rice/wallpaper.conf" "$conf/porsche-rice/wallpaper.conf"
fi

# Dark GTK 3 applications with the same icons, unless you already have settings.
if [[ ! -e $conf/gtk-3.0/settings.ini ]]; then
    info "Creating gtk-3.0/settings.ini"
    run install -Dm644 "$root/config/gtk-3.0/settings.ini" "$conf/gtk-3.0/settings.ini"
fi

# The first backup marks the original state, even when there was nothing to save.
if [[ ! -d $data/backups ]]; then run mkdir -p "$backup"; fi

# --- Back up, then install ----------------------------------------------------
for i in "${!sources[@]}"; do
    src="$root/${sources[i]}" dst="${targets[i]}"
    if [[ -e $dst ]] && diff -rq "$src" "$dst" >/dev/null 2>&1; then continue; fi
    if [[ -e $dst || -L $dst ]]; then
        rel=${dst#"$HOME"/}
        info "Backing up ~/$rel"
        run mkdir -p "$backup/$(dirname "$rel")"
        run cp -a "$dst" "$backup/$rel"
        # Directories are replaced whole; the backup above holds the old copy.
        if [[ -d $dst && ! -L $dst ]]; then run rm -rf "$dst"; fi
    fi
    info "Installing ${dst/#"$HOME"/\~}"
    run mkdir -p "$(dirname "$dst")"
    run cp -aT --remove-destination "$src" "$dst"
done

# kitty.conf is yours: only one include line is added.
kitty="$conf/kitty/kitty.conf"
if ! grep -qxF 'include porsche.conf' "$kitty" 2>/dev/null; then
    info "Adding 'include porsche.conf' to kitty.conf"
    if [[ -f $kitty ]]; then run mkdir -p "$backup/.config/kitty"; run cp -a "$kitty" "$backup/.config/kitty/kitty.conf"; fi
    if ((!dry)); then printf 'include porsche.conf\n' >>"$kitty"; fi
fi

# .zshrc is yours too. The line goes first, so your own settings win.
if ! grep -qxF "$zshline" "$zshrc" 2>/dev/null; then
    info "Adding one line to ${zshrc/#"$HOME"/\~}"
    if ((!dry)); then
        old=""
        if [[ -f $zshrc ]]; then mkdir -p "$backup"; cp -aL "$zshrc" "$backup/.zshrc"; old=$(<"$zshrc"); fi
        printf '%s\n' "$zshline" ${old:+"$old"} >"$zshrc"
    fi
fi

# Dolphin rewrites dolphinrc itself, so only the theme keys are set. They apply to
# Dolphin alone; other KDE applications keep their own colours.
if command -v kwriteconfig6 >/dev/null; then
    run kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme PorscheRetrowave
    run kwriteconfig6 --file dolphinrc --group Icons --key Theme Papirus-Porsche
fi

# Colours of the chosen theme, for the programs that Quickshell does not draw.
run "$bin/porsche-theme" apply || warn "Could not apply the theme; the default colours are used."
run "$bin/porsche-spotify" setup
run "$bin/porsche-firefox" setup || warn "Firefox keeps its own look."
if ((packages)) && [[ -d /usr/lib/firefox ]]; then run "$bin/porsche-firefox" live || warn "Firefox shows a new theme only after a restart."; fi
if command -v sddm-greeter-qt6 >/dev/null; then run "$bin/porsche-login" setup || warn "The sign-in screen stays as it was."; fi

# Papirus-Porsche is Papirus-Dark with its own violet folders: links only, no copies.
icons="${data%/*}/icons/Papirus-Porsche"
violet_folders() {
    local size dir icon target dirs=()
    rm -rf "$icons"
    for size in 16 22 24 32 48 64 96; do
        dir="/usr/share/icons/Papirus-Dark/${size}x${size}/places"
        [[ -d $dir ]] || continue
        dirs+=("${size}x${size}/places")
        mkdir -p "$icons/${size}x${size}/places"
        for icon in "$dir"/*.svg; do
            target=$(readlink -f "$icon")
            [[ $target == *-blue* && -e ${target/-blue/-violet} ]] || continue
            ln -s "${target/-blue/-violet}" "$icons/${size}x${size}/places/${icon##*/}"
        done
    done
    {
        printf '[Icon Theme]\nName=Papirus-Porsche\nInherits=Papirus-Dark\nDirectories=%s\n' "$(IFS=,; echo "${dirs[*]}")"
        for dir in "${dirs[@]}"; do printf '\n[%s]\nContext=Places\nSize=%s\nType=Fixed\n' "$dir" "${dir%%x*}"; done
    } >"$icons/index.theme"
}
if [[ -d /usr/share/icons/Papirus-Dark ]]; then run violet_folders; fi

# --- Services -----------------------------------------------------------------
enable_system() {
    systemctl cat "$1" >/dev/null 2>&1 || return 0
    systemctl is-enabled --quiet "$1" 2>/dev/null || { info "Enabling $1"; run sudo systemctl enable --now "$1" || warn "Could not enable $1"; }
}
if ((packages)); then
    # NetworkManager is only enabled if nothing else manages the network.
    if ! systemctl is-active --quiet systemd-networkd iwd dhcpcd; then enable_system NetworkManager.service; fi
    enable_system bluetooth.service
    run systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service || warn "Could not enable the audio services"
fi
# Only one program can receive notifications, and D-Bus would start dunst first.
if systemctl --user cat dunst.service >/dev/null 2>&1 && [[ $(systemctl --user is-enabled dunst.service 2>/dev/null) != masked* ]]; then
    info "Masking dunst for your user (Quickshell handles notifications now)"
    run mkdir -p "$backup"
    run touch "$backup/dunst-was-unmasked"
    run systemctl --user mask --now dunst.service
fi

# --- Check --------------------------------------------------------------------
if ((!dry)) && command -v Hyprland >/dev/null; then
    if Hyprland --verify-config -c "$conf/hypr/hyprland.lua" 2>&1 | grep -q '^config ok'; then
        info "Hyprland configuration verified."
    else
        warn "Hyprland reports a configuration problem. Details: Hyprland --verify-config"
    fi
fi
for c in qs mpvpaper hyprlock hyprsunset; do command -v "$c" >/dev/null || warn "Not installed yet: $c"; done

info "Finished."
if [[ -d $backup ]]; then echo "    Backup: $backup"; fi
cat <<'T'
    Next:
      1. Download the wallpaper (docs/WALLPAPER.md), then run:
           ~/.local/bin/porsche-wallpaper set ~/Downloads/<file>.mp4
      2. Log out and back in.
T
if [[ -f /etc/default/grub ]] && command -v grub-mkconfig >/dev/null; then
    echo "    Optional: the same look for the GRUB menu: ~/.local/bin/porsche-login boot"
fi
