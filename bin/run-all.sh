#!/usr/bin/env sh
set -eu
cd "$HOME/organizations/Mozart-lab"
failed=0
while read -r name; do
  echo "=== $name ==="
  "./$name/bin/install.sh" "$@" </dev/null || { echo "Failed: $name" >&2; failed=1; }
done < bin/repos.txt
exit "$failed"
