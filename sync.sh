#!/usr/bin/env bash
set -euo pipefail

UPSTREAM="${PSTACK_UPSTREAM:-$HOME/Projects/cursor-plugins}"
DEST="${PSTACK_DEST:-$HOME/Projects/pstack}"

if [[ ! -d "$UPSTREAM/.git" ]]; then
  git clone --depth 1 --filter=blob:none --sparse https://github.com/cursor/plugins.git "$UPSTREAM"
  git -C "$UPSTREAM" sparse-checkout set pstack
else
  git -C "$UPSTREAM" fetch origin main
  git -C "$UPSTREAM" pull --ff-only origin main
  git -C "$UPSTREAM" sparse-checkout set pstack
fi

mkdir -p "$DEST"
rsync -a --delete \
  --exclude '.git/' \
  --exclude 'UPSTREAM.md' \
  --exclude 'sync.sh' \
  "$UPSTREAM/pstack/" "$DEST/"

python3 - <<'PY'
import json
from pathlib import Path
p = Path.home() / "Projects/pstack/.cursor-plugin/plugin.json"
print("pstack version", json.loads(p.read_text())["version"])
PY
