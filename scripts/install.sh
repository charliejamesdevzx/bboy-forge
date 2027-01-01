#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")/.."
dest=${PREFIX:-"$HOME/.local"}/bin
case $dest in /*) ;; *) exit 2 ;; esac
mkdir -p "$dest"
target=$dest/forge
mkdir "$dest/.forge-install-lock"
trap 'rmdir "$dest/.forge-install-lock"' EXIT
if [ -e "$target" ] || [ -L "$target" ]; then
  if [ -L "$target" ] || [ ! -f "$target" ] || ! grep -qx '# bboy-forge executable' "$target"; then
    echo "Refusing to replace $target" >&2; exit 1
  fi
fi
assets=$dest/../share/bboy-forge/skills
if [ "${1:-install}" = install ]; then
  mkdir -p "$assets"
  for file in share/bboy-forge/skills/*.md; do
    item=$assets/${file##*/}
    [ ! -L "$item" ] || exit 1
    cp "$file" "$item"
  done
elif [ "$1" = uninstall ]; then
  for file in share/bboy-forge/skills/*.md; do rm -f "$assets/${file##*/}"; done
  rmdir "$assets" "${assets%/*}" 2>/dev/null || :
fi
case ${1:-install} in
uninstall) rm -f "$target" ;;
install)
  tmp=$(mktemp "$dest/.forge.XXXXXXXX")
  cp bin/forge "$tmp"
  chmod 755 "$tmp"
  mv -f "$tmp" "$target"
  ;;
*) exit 2 ;;
esac
