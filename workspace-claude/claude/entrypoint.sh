#!/usr/bin/env bash
set -e

# Detect the UID/GID of the mounted /workspace directory (from the host)
HOST_UID=$(stat -c '%u' /workspace)
HOST_GID=$(stat -c '%g' /workspace)

# Current UID/GID of the in-container 'claude' user
CLAUDE_UID=$(id -u claude)
CLAUDE_GID=$(id -g claude)

# Remap the group to match the host GID so file permissions are consistent.
# Skip if the host GID is root (0) or already matches.
if [ "$HOST_GID" != "0" ] && [ "$HOST_GID" != "$CLAUDE_GID" ]; then
    groupmod --non-unique -g "$HOST_GID" claude
fi

# Remap the user to match the host UID for the same reason.
# Skip if the host UID is root (0) or already matches.
if [ "$HOST_UID" != "0" ] && [ "$HOST_UID" != "$CLAUDE_UID" ]; then
    usermod --non-unique -u "$HOST_UID" claude
fi

# usermod/groupmod only update /etc/passwd and /etc/group; they do NOT
# change ownership of existing files. Re-chown the home directory so the
# claude user can still write there (caches, config, etc.) after remapping.
chown -R claude: /home/claude

exec gosu claude "$@"
