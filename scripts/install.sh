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
assets=${dest%/*}/share/bboy-forge/skills
for dir in "${dest%/*}/share" "${assets%/*}" "$assets"; do
  [ ! -L "$dir" ] || {
    echo "Refusing symlink $dir" >&2; exit 1
  }
done
manifest=$assets/.installed
[ ! -L "$manifest" ] || exit 1
owned() {
  [ -f "$1" ] && [ ! -L "$1" ] && [ -f "$manifest" ] &&
    grep -Fqx "$(git hash-object --no-filters "$1") ${1##*/}" "$manifest"
}
if [ "${1:-install}" = install ]; then
  mkdir -p "$assets"
  for file in share/bboy-forge/skills/*.md; do
    item=$assets/${file##*/}
    if [ -e "$item" ] || [ -L "$item" ]; then
      owned "$item" || {
        echo "Preserving $item" >&2; exit 1
      }
    fi
  done
  list=$(mktemp "$assets/.list.XXXXXXXX")
  for file in share/bboy-forge/skills/*.md; do
    item=$assets/${file##*/}
    tmp=$(mktemp "$assets/.skill.XXXXXXXX")
    cp "$file" "$tmp"
    mv -f "$tmp" "$item"
    printf '%s %s\n' "$(git hash-object --no-filters "$item")" "${item##*/}" >>"$list"
  done
  mv -f "$list" "$manifest"
elif [ "$1" = uninstall ]; then
  for file in share/bboy-forge/skills/*.md; do
    item=$assets/${file##*/}
    if owned "$item"; then rm -f "$item"; fi
  done
  rm -f "$manifest"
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
