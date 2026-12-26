#!/usr/bin/env sh
set -eu
root="$HOME/organizations/Mozart-lab"
mkdir -p "$root"
while read -r name; do
  src="$HOME/$name"
  dest="$root/$name"
  if [ ! -d "$dest" ]; then
    [ ! -L "$src" ] && [ ! -e "$dest" ] && [ ! -L "$dest" ] || exit 1
    [ "$(git -C "$src" remote get-url origin)" = "https://github.com/Mozart-lab/$name.git" ] || exit 1
    mv "$src" "$dest"
  fi
  [ "$(git -C "$dest" remote get-url origin)" = "https://github.com/Mozart-lab/$name.git" ] || exit 1
  if [ ! -e "$src" ]; then ln -s "$dest" "$src"; fi
  [ "$src" -ef "$dest" ] || exit 1
done < "$(dirname "$0")/repos.txt"
