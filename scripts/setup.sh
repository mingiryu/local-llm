#!/usr/bin/env bash
# One-time (idempotent) machine setup: install Ollama, configure and start it,
# then download the artifacts via pull.sh.
#
# Usage: scripts/setup.sh [--skip-pull]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "!! missing: $1. $2" >&2; exit 1; }
}

[[ "$(uname -s)" == "Darwin" ]] || { echo "!! this setup targets macOS" >&2; exit 1; }
need brew   "Install Homebrew: https://brew.sh"
need docker "Install Docker Desktop: https://www.docker.com/products/docker-desktop"
docker info >/dev/null 2>&1 || { echo "!! Docker is not running. Start Docker Desktop." >&2; exit 1; }

# Ollama runs natively (not in Docker) so it can use the Apple GPU via Metal.
if ! command -v ollama >/dev/null 2>&1; then
  echo "==> installing ollama"
  brew install ollama
fi

# Server settings: flash attention + quantized KV cache keep memory use down,
# 32k context is the minimum that is useful for agent work.
echo "==> configuring ollama"
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl setenv OLLAMA_KV_CACHE_TYPE q8_0
launchctl setenv OLLAMA_CONTEXT_LENGTH "${OLLAMA_CONTEXT_LENGTH:-32768}"

echo "==> (re)starting ollama service"
brew services restart ollama >/dev/null
for _ in $(seq 1 30); do
  curl -fsS localhost:11434/api/version >/dev/null 2>&1 && break
  sleep 1
done
curl -fsS localhost:11434/api/version >/dev/null 2>&1 \
  || { echo "!! ollama did not come up on :11434" >&2; exit 1; }

# Coding agent (runs on the host so it has access to your project toolchains).
if ! command -v opencode >/dev/null 2>&1; then
  echo "==> installing opencode"
  brew install opencode
fi
"$ROOT/scripts/link-agent-config.sh"

if [[ "${1:-}" != "--skip-pull" ]]; then
  "$ROOT/scripts/pull.sh" all
fi

echo "==> setup complete. Next: task up"
