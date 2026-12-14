# local-llm

A local LLM setup for Apple Silicon Macs. Ollama runs natively so it can use the
GPU through Metal, and Open WebUI runs in Docker as the chat front end.

## Requirements

- macOS on Apple Silicon (developed on an M4 Pro, 48 GB)
- [Homebrew](https://brew.sh)
- [Docker Desktop](https://www.docker.com/products/docker-desktop)
- [go-task](https://taskfile.dev): `brew install go-task`
- About 25 GB of free disk space

## Quick start

```bash
task setup   # install and configure Ollama, then download the image and model
task up      # start Ollama and the web app
task open    # open http://localhost:3000
```

Open WebUI runs without a login (`WEBUI_AUTH=False`). The port is bound to
`127.0.0.1`, so only this machine can reach it. Do not expose it on other
interfaces while auth is off.

## Tasks

| Task | Description |
|---|---|
| `task setup` | One-time setup and download |
| `task pull` | Download the image and model (retries, resumable) |
| `task pull:image` / `task pull:model` | Download one of them |
| `task up` / `task down` / `task restart` | Start, stop or restart the web app |
| `task open` | Open the web app in the browser |
| `task logs` | Follow web app logs |
| `task status` | Show Ollama, installed and loaded models, containers |
| `task chat` | Chat with the model in the terminal |
| `task ollama:stop` | Stop the Ollama service to free RAM |
| `task reset` | Delete web app data, with confirmation |

## Coding agent

[OpenCode](https://opencode.ai) is installed by `task setup` and pointed at the
local Ollama endpoint through `config/opencode.json` (symlinked to
`~/.config/opencode/opencode.json`). Run it from any project:

```bash
cd ~/some-project
opencode
```

File edits and shell commands ask for permission first. The `opencode/*-free`
models listed by `opencode models` are hosted remotely, so pick the `ollama/*`
model if you want everything to stay on this machine. If you change the model
name, update it in `config/opencode.json` too.

## Choosing a model

The default is `qwen3.8:27b`. Override it per command:

```bash
task pull:model MODEL=gemma4:31b
task chat MODEL=gemma4:31b
```

Browse available models at <https://ollama.com/library>.

## Notes

- Docker on macOS cannot access the Apple GPU, which is why Ollama is not in a
  container. The web app reaches it at `host.docker.internal:11434`.
- Ollama is started with flash attention, a q8 KV cache and a 32k context
  (see `scripts/setup.sh`).
- The download scripts retry and resume, which helps on unreliable networks.
