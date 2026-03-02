FROM node:23-bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       openssh-server \
       ca-certificates \
       bash \
       dumb-init \
       netcat-openbsd \
       procps \
       git \
       curl \
       xz-utils \
       python3 \
       make \
       g++ \
    && npm install -g openclaw \
    && ARCH="$(dpkg --print-architecture)" \
    && case "$ARCH" in \
         amd64) FB_ARCH="linux-amd64"; TTYD_BIN="ttyd.x86_64" ;; \
         arm64) FB_ARCH="linux-arm64"; TTYD_BIN="ttyd.aarch64" ;; \
         *) echo "Unsupported arch: $ARCH" && exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/filebrowser/filebrowser/releases/download/v2.31.2/${FB_ARCH}-filebrowser.tar.gz" \
       | tar -xz -C /usr/local/bin filebrowser \
    && curl -fsSL "https://github.com/tsl0922/ttyd/releases/download/1.7.7/${TTYD_BIN}" \
       -o /usr/local/bin/ttyd \
    && chmod +x /usr/local/bin/filebrowser /usr/local/bin/ttyd \
    && mkdir -p /var/run/sshd /workspace /home/claw/.ssh \
    && useradd -m -s /bin/bash claw \
    && chown -R claw:claw /home/claw /workspace \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY openclaw-tui-shell /usr/local/bin/openclaw-tui-shell

RUN chmod 755 /usr/local/bin/entrypoint.sh /usr/local/bin/openclaw-tui-shell

EXPOSE 2222 7681 8080

WORKDIR /workspace

ENTRYPOINT ["/usr/bin/dumb-init", "--", "/usr/local/bin/entrypoint.sh"]