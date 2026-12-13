# Claude Code containerized workspace

This directory provides everything needed to run [Claude Code](https://claude.ai/code) inside a Docker container, mounting the current directory as the workspace. It is designed to be dropped into a project via a Nix flake template.

## Contents

```
justfile          # task runner commands (build, run, clean, purge)
claude/
  Dockerfile      # Ubuntu 22.04 image with Claude Code, Node 24, uv, claude-mem
  entrypoint.sh   # UID/GID remapping so container files are owned by the host user
  statusline.sh   # custom statusline script for Claude Code (requires configuration in `settings.json` in order to use it)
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

**2. Run Claude Code in the current project directory** (pass the workspace subdirectory, defaults to current directory)

```bash
just run
# or
just run subdirectory
```

This mounts the current directory as `/workspace` inside the container. Three named Docker volumes are created automatically to persist state across runs:

| Volume | Purpose |
|---|---|
| `claude-state` | Claude Code session state (`~/.claude`) |
| `claude-mem-state` | claude-mem memory (`~/.claude-mem`) |
| `claude-config` | Authentication token (`~/.claude-config`, where `~/.claude.json` is symlinked) |

The entrypoint remaps the container's `claude` user to match the host UID/GID, so all files written inside the container are owned by your host user.

**3. Cleanup**

```bash
just clean   # remove the Docker image
just purge   # delete all persistent volumes (loses Claude state and auth)
```

