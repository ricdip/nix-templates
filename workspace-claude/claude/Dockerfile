FROM ubuntu:22.04

# Create a build-phase variable (can be passed with `docker build --build-arg TZ=Europe/Rome .`) with default UTC
ARG TZ=UTC

RUN echo $TZ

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

# Add user claude
RUN groupadd -g 1000 claude && \
    useradd -m -u 1000 -g claude -s /bin/bash claude

# Create workspace directory
RUN mkdir -p /workspace && \
    chown claude:claude /workspace

# Set useful env variables
ENV HOME=/home/claude
ENV EDITOR=vim
ENV VISUAL=vim

WORKDIR /tmp

# Install node: https://nodesource.com/products/distributions
RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash
RUN apt-get install -y nodejs

# switch to claude user
USER claude

# Install uv: https://docs.astral.sh/uv/getting-started/installation/
RUN curl -LsSf https://astral.sh/uv/install.sh | bash

# Install claude: https://code.claude.com/docs/en/quickstart
RUN curl -fsSL https://claude.ai/install.sh | bash

# Install claude-mem
RUN npx claude-mem install

WORKDIR /home/claude

# Handle .claude.json persistence
RUN mkdir -p .claude-config && \
    mv .claude.json .claude-config && \
    ln -s /home/claude/.claude-config/.claude.json /home/claude/.claude.json

# Add usable custom statusline script
COPY statusline.sh /home/claude/.claude/statusline.sh

# Switch to root user for chmod statusline script and handle entrypoint script
USER root

RUN chmod +x /home/claude/.claude/statusline.sh

# Add entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /workspace

# Entrypoint script that will always be executed
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Default arguments passed to the entrypoint script
CMD ["bash"]
