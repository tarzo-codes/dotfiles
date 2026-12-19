#!/usr/bin/env bash
# =============================================================================
# build.sh — build niri with app icons in the Alt+Tab (recent-windows) switcher.
#   bash ~/dotfiles/niri-mru-icons/build.sh
# Uses Arch's own niri recipe + mru-icons.patch (icon left of each title under
# the live preview). Installed as niri <ver>-<rel>.1, so a newer official niri
# replaces it on update; just re-run this script afterwards to get icons back.
# Undo: sudo pacman -S niri   (reinstalls the official build)
# Takes effect after logging out and back in (Super+Shift+E).
# =============================================================================
set -uo pipefail
[[ $EUID -ne 0 ]] || { echo "run as your user, not root"; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd)
W=$HERE/build
say() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }
die() { printf '\e[31m✗ %s\e[0m\n' "$*"; exit 1; }
sudo -v || exit 1

say "Build tools"
sudo pacman -S --needed --noconfirm base-devel rust clang git || die "couldn't install build tools"

say "Arch's niri recipe"
rm -rf "$W" && git clone -q --depth 1 https://gitlab.archlinux.org/archlinux/packaging/packages/niri.git "$W" || die "clone failed"
cp "$HERE/mru-icons.patch" "$W/"
cd "$W"
python3 - <<'PY' || exit 1
import re
s = open("PKGBUILD").read()
s = re.sub(r"(?m)^pkgrel=(\S+)", lambda m: f"pkgrel={m.group(1)}.1", s, count=1)
s = re.sub(r"(?ms)^source=\((.*?)\)", lambda m: f"source=({m.group(1)}\n        mru-icons.patch)", s, count=1)
for k in ("sha512sums", "b2sums"):
    s = re.sub(rf"(?ms)^{k}=\((.*?)\)", lambda m: f"{k}=({m.group(1)}\n        'SKIP')", s, count=1)
s = s.replace("prepare() {\n  cd $pkgname-$pkgver\n",
              "prepare() {\n  cd $pkgname-$pkgver\n  patch -Np1 -i ../mru-icons.patch\n", 1)
assert "mru-icons.patch\n" in s.split("prepare()")[1], "prepare() not patched"
open("PKGBUILD", "w").write(s)
PY
grep -nE '^pkg(ver|rel)=|mru-icons' PKGBUILD

say "Building (about 5-15 minutes)"
makepkg -sf --nocheck --noconfirm || die "build failed — copy the last error lines to Claude"

say "Installing"
sudo pacman -U --noconfirm "$W"/niri-[0-9]*.pkg.tar.zst || die "install failed"
pacman -Q niri
printf '\n\e[32mDone.\e[0m Log out and back in (Super+Shift+E) to run the new niri, then Alt+Tab.\n'
