#!/usr/bin/env bash
set -e

# Detect the UID/GID of the mounted /workspace directory (from the host)
HOST_UID=$(stat -c '%u' /workspace)
HOST_GID=$(stat -c '%g' /workspace)

# Current UID/GID of the in-container 'opencode' user
OPENCODE_UID=$(id -u opencode)
OPENCODE_GID=$(id -g opencode)

# Remap the group to match the host GID so file permissions are consistent.
# Skip if the host GID is root (0) or already matches.
if [ "$HOST_GID" != "0" ] && [ "$HOST_GID" != "$OPENCODE_GID" ]; then
    groupmod --non-unique -g "$HOST_GID" opencode
fi

# Remap the user to match the host UID for the same reason.
# Skip if the host UID is root (0) or already matches.
if [ "$HOST_UID" != "0" ] && [ "$HOST_UID" != "$OPENCODE_UID" ]; then
    usermod --non-unique -u "$HOST_UID" opencode
fi

# usermod/groupmod only update /etc/passwd and /etc/group; they do NOT
# change ownership of existing files. Re-chown the home directory so the
# opencode user can still write there (caches, config, etc.) after remapping.
chown -R opencode: /home/opencode

exec gosu opencode "$@"
