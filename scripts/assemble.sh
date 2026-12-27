#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
dest=${1:?Specify a new build directory}
test ! -e "$dest"
git clone --no-checkout --filter=blob:none https://github.com/OpenTodoApp/OpenTodo.git "$dest"
git -C "$dest" checkout --detach "$(cat "$root/UPSTREAM_COMMIT")"
for p in internal cmd deploy docs; do
  if [ -d "$root/$p" ]; then cp -a "$root/$p/." "$dest/$p/"; fi
done
