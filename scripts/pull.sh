#!/usr/bin/env bash
# Download artifacts (Docker image + Ollama model) with retries and resume.
# Safe to re-run: finished layers and model blobs are cached, so each attempt
# only fetches what is missing. Useful on flaky links (e.g. a phone hotspot).
#
# Usage: scripts/pull.sh [all|image|model]
# Env:   MODEL (default qwen3.8:27b), MAX_ATTEMPTS (default 30)
set -euo pipefail

MODEL="${MODEL:-qwen3.8:27b}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-30}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

retry() {
  local label="$1"; shift
  local i
  for ((i = 1; i <= MAX_ATTEMPTS; i++)); do
    echo "==> $label (attempt $i/$MAX_ATTEMPTS)"
    if "$@"; then
      return 0
    fi
    echo "    failed, retrying in 5s"
    sleep 5
  done
  echo "!! $label failed after $MAX_ATTEMPTS attempts" >&2
  return 1
}

pull_image() {
  retry "docker compose pull" docker compose -f "$ROOT/docker-compose.yml" pull
}

pull_model() {
  curl -fsS localhost:11434/api/version >/dev/null 2>&1 \
    || { echo "!! Ollama is not running. Run: task setup (or: brew services start ollama)" >&2; return 1; }
  retry "ollama pull $MODEL" ollama pull "$MODEL"
}

case "${1:-all}" in
  image) pull_image ;;
  model) pull_model ;;
  all)   pull_image; pull_model ;;
  *) echo "usage: $0 [all|image|model]" >&2; exit 2 ;;
esac
