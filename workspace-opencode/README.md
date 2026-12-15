# opencode containerized workspace

This directory provides everything needed to run [opencode](https://opencode.ai) inside a Docker container, mounting the current directory as the workspace. It is designed to be dropped into a project via a Nix flake template.

## Contents

```
justfile          # task runner commands (build, run, exec, ollama, clean, purge)
opencode/
  Dockerfile      # Ubuntu 22.04 image with opencode (v2), Node 24, uv
  entrypoint.sh   # UID/GID remapping so container files are owned by the host user
```

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/)
- [just](https://github.com/casey/just)

## Usage

**1. Build the image** (pass your timezone, defaults to `Europe/Rome`)

```bash
just build
# or
just build America/New_York
```

**2. Run opencode in the current project directory** (pass the workspace subdirectory, defaults to current directory)

```bash
just run
# or
just run subdirectory
```

This mounts the current directory as `/workspace` inside the container. Three named Docker volumes are created automatically to persist state across runs:

| Volume | Purpose |
|---|---|
| `opencode-data` | Data dir (`~/.local/share/opencode`): session database, auth, logs, snapshots |
| `opencode-state` | State dir (`~/.local/state/opencode`): UI/plugin state (and logs/sessions on XDG-compliant layouts) |
| `opencode-config` | Global config (`~/.config/opencode`) |

Because the credentials file (`~/.local/share/opencode/auth.json`) lives inside the data volume, your authentication persists across runs: run `opencode auth login` once and paste a provider API key.

The entrypoint remaps the container's `opencode` user to match the host UID/GID, so all files written inside the container are owned by your host user.

**3. Install extra packages (optional)**

opencode runs as the unprivileged `opencode` user, so it cannot install system packages itself. While the container is running (`just run`), you can open a root shell from another terminal and install them yourself:

```bash
just exec                              # open a root shell in the container
# or run a command directly
just exec apt-get update
just exec apt-get install -y <packages>
```

> **Note:** packages installed this way live in the container filesystem, which is discarded on exit (the container runs with `--rm`). For persistent tooling, add it to `opencode/Dockerfile` instead.

**4. Connect to a local Ollama (optional)**

You can point opencode at a local [Ollama](https://ollama.com) instance. The key detail is networking: inside the container `localhost` is the container itself, so opencode must reach Ollama over a shared Docker network (or via the host gateway).

Start an Ollama container and pull a model (defaults to `qwen2.5-coder:7b`):

```bash
just ollama
# or a specific model
just ollama llama3.1:8b
```

This creates a shared `ai-net` network and runs Ollama (listening on `0.0.0.0`) reachable as `http://ollama:11434`. Then launch opencode **on the same network**:

```bash
just run . ai-net
```

Finally, configure the provider once in `~/.config/opencode/opencode.json` inside the container (it persists in the `opencode-config` volume):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "ollama/qwen2.5-coder:7b",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": {
        "baseURL": "http://ollama:11434/v1"
      },
      "models": {
        "qwen2.5-coder:7b": { "name": "Qwen2.5 Coder 7B" }
      }
    }
  }
}
```

Notes:

- The trailing `/v1` is required (Ollama's OpenAI-compatible endpoint); no API key is needed.
- The model name must match `ollama list` exactly (tag included), and it must support tool/function calling to use opencode's tools.
- If Ollama runs **on the host** instead of a container, start Ollama with `OLLAMA_HOST=0.0.0.0` and set `baseURL` to `http://host.docker.internal:11434/v1`. Note that `just run` does not pass `--add-host`, so for this variant either run the container manually with `--add-host=host.docker.internal:host-gateway` (plus the same `-v` volume mounts as the `run` recipe) or add that flag to the `run` recipe in the `justfile`.
- If Ollama runs **on another device on the network**, skip `just ollama` and `ai-net` entirely: just set `baseURL` to `http://<ip>:11434/v1` and launch with plain `just run` (the container reaches the LAN through the default bridge). The remote Ollama must listen on `OLLAMA_HOST=0.0.0.0` with port `11434` reachable. Ollama has no authentication, so only do this over a trusted network/VPN; otherwise front it with an authenticating proxy and pass a bearer token via the provider's `apiKey` option.
- Stop Ollama with `just ollama-stop` (the model volume is kept).

**5. Cleanup**

```bash
just clean   # remove the Docker image
just purge   # delete all persistent volumes (loses opencode state and auth)
```
