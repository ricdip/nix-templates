FROM ubuntu:22.04

# Create a build-phase variable (can be passed with `docker build --build-arg TZ=Europe/Rome .`) with default UTC
ARG TZ=UTC

# Create permanent variables in the image
ENV TZ=$TZ
ENV DEBIAN_FRONTEND=noninteractive

# Install basic development tools
RUN apt-get update && apt-get install -y --no-install-recommends \
  curl \
  ca-certificates \
  ripgrep \
  less \
  git \
  procps \
  fzf \
  man-db \
  unzip \
  zip \
  wget \
  gnupg2 \
  jq \
  nano \
  vim \
  python3 \
  python3-pip \
  build-essential \
  openssh-client \
  tzdata \
  gh \
  gosu \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# Add user opencode
RUN groupadd -g 1000 opencode && \
    useradd -m -u 1000 -g opencode -s /bin/bash opencode

# Create workspace directory
RUN mkdir -p /workspace && \
    chown opencode:opencode /workspace

# Set useful env variables
ENV HOME=/home/opencode
ENV EDITOR=vim
ENV VISUAL=vim

WORKDIR /tmp

# Install node: https://nodesource.com/products/distributions
RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash
RUN apt-get install -y nodejs

# Install opencode (v2) globally as root so the binary is available to every user: https://opencode.ai
RUN npm install -g @opencode/cli

# npm (run as root with HOME=/home/opencode) and the opencode postinstall may
# create root-owned files under /home/opencode; restore ownership so the
# opencode user can write there afterwards (uv install, caches, config, etc.)
RUN chown -R opencode:opencode /home/opencode

# switch to opencode user
USER opencode

# Install uv: https://docs.astral.sh/uv/getting-started/installation/
RUN curl -LsSf https://astral.sh/uv/install.sh | bash

WORKDIR /home/opencode

# Pre-create the directories that will be mounted as volumes so Docker seeds
# them cleanly and ownership is correct:
# - ~/.local/share/opencode : database, sessions, auth, logs, snapshots
# - ~/.local/state/opencode : UI/plugin state (and logs/sessions if XDG-compliant)
# - ~/.config/opencode      : global configuration
RUN mkdir -p .local/share/opencode .local/state/opencode .config/opencode

# Switch to root user to handle the entrypoint script
USER root

# Add entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /workspace

# Entrypoint script that will always be executed
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Default arguments passed to the entrypoint script
CMD ["bash"]
