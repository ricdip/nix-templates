# opencode containerized workspace

This directory provides everything needed to run [opencode](https://opencode.ai) inside a Docker container, mounting the current directory as the workspace. It is designed to be dropped into a project via a Nix flake template.

## Contents

```
justfile          # task runner commands (build, run, exec, clean, purge)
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

**4. Cleanup**

```bash
just clean   # remove the Docker image
just purge   # delete all persistent volumes (loses opencode state and auth)
```
