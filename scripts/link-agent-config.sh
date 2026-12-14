#!/usr/bin/env bash
# Symlink the repo's OpenCode config into ~/.config/opencode so it stays
# version-controlled. Refuses to overwrite an existing, different config.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/config/opencode.json"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
DEST="$DEST_DIR/opencode.json"

mkdir -p "$DEST_DIR"

if [[ -L "$DEST" && "$(readlink "$DEST")" == "$SRC" ]]; then
  echo "==> opencode config already linked"
elif [[ -e "$DEST" || -L "$DEST" ]]; then
  echo "!! $DEST already exists and is not this repo's config." >&2
  echo "   Move it aside, then re-run: mv \"$DEST\" \"$DEST.bak\"" >&2
  exit 1
else
  ln -s "$SRC" "$DEST"
  echo "==> linked $DEST -> $SRC"
fi
