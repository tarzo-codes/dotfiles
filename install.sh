#!/usr/bin/env bash
# =============================================================================
# install.sh — set up this niri + Noctalia desktop on a fresh Arch install.
#   git clone https://github.com/tarzo-codes/dotfiles ~/dotfiles
#   bash ~/dotfiles/install.sh
# Existing files are moved to <name>.bak-<date> before being replaced.
# =============================================================================
set -euo pipefail
[[ $EUID -ne 0 ]] || { echo "Run as your user, not root."; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)
say() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }

backup() { [[ -e $1 || -L $1 ]] && mv "$1" "$1.bak-$STAMP" && echo "  backed up $1"; true; }
link() {  # link <repo file> <target>
  mkdir -p "$(dirname "$2")"
  [[ $(readlink -f "$2" 2>/dev/null) == "$1" ]] && return
  backup "$2"; ln -s "$1" "$2"; echo "  linked $2"
}

say "Packages"
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' "$HERE/packages.txt")

say "niri config"
link "$HERE/config/niri/config.kdl"   ~/.config/niri/config.kdl
link "$HERE/config/niri/noctalia.kdl" ~/.config/niri/noctalia.kdl

say "Noctalia settings"
# Copied, not linked: Noctalia rewrites this file when you change settings.
mkdir -p ~/.local/state/noctalia
backup ~/.local/state/noctalia/settings.toml
sed "s#@HOME@#$HOME#g" "$HERE/state/noctalia/settings.toml" > ~/.local/state/noctalia/settings.toml
link "$HERE/config/noctalia-shell/env.bash" ~/.config/noctalia-shell/env.bash

say "Shell: tarsh, Starship prompt, fastfetch"
link "$HERE/config/tarsh/tarshrc"  ~/.config/tarsh/tarshrc
link "$HERE/config/tarsh/config.t" ~/.config/tarsh/config.t
link "$HERE/config/fastfetch/config.jsonc" ~/.config/fastfetch/config.jsonc
link "$HERE/config/fastfetch/mini.jsonc"   ~/.config/fastfetch/mini.jsonc
# Copied, not linked: noctalia-shell-colors rewrites it when the colours change.
backup ~/.config/starship.toml
cp "$HERE/config/starship.toml" ~/.config/starship.toml
if ! command -v tarsh >/dev/null; then
  [[ -d ~/Tarsh ]] || git clone https://github.com/tarzo-codes/Tarsh.git ~/Tarsh
  (cd ~/Tarsh && ./install.sh --yes --default-shell)
fi

say "Scripts in ~/.local/bin"
for f in "$HERE"/bin/*; do chmod +x "$f"; link "$f" ~/.local/bin/"$(basename "$f")"; done

say "systemd user services"
for f in "$HERE"/config/systemd/user/*.service; do link "$f" ~/.config/systemd/user/"$(basename "$f")"; done
systemctl --user daemon-reload
systemctl --user enable noctalia.service

say "Login screen (greetd + Noctalia greeter)"
if [[ -f /etc/greetd/config.toml ]] && ! cmp -s "$HERE/system/greetd/config.toml" /etc/greetd/config.toml; then
  sudo cp /etc/greetd/config.toml "/etc/greetd/config.toml.bak-$STAMP"
fi
sudo install -Dm644 "$HERE/system/greetd/config.toml" /etc/greetd/config.toml
current=$(readlink /etc/systemd/system/display-manager.service 2>/dev/null || true)
if [[ $current != *greetd.service ]]; then
  [[ -n $current ]] && sudo systemctl disable "$(basename "$current")"
  sudo systemctl enable greetd.service
fi

mkdir -p ~/Pictures/wallapper ~/Pictures/Screenshots ~/Videos/Recordings

printf '\n\e[32mDone.\e[0m Reboot (or log out) and pick Niri at the login screen.\n'
printf 'Optional: bash %s/niri-mru-icons/build.sh  (patched niri with icons in Alt+Tab)\n' "$HERE"
