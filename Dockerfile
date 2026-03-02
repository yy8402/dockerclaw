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
    && npm install -g openclaw \
    && mkdir -p /var/run/sshd /workspace /home/claw/.ssh \
    && useradd -m -s /bin/bash claw \
    && chown -R claw:claw /home/claw /workspace \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY openclaw-tui-shell /usr/local/bin/openclaw-tui-shell

RUN chmod 755 /usr/local/bin/entrypoint.sh /usr/local/bin/openclaw-tui-shell

EXPOSE 2222

WORKDIR /workspace

ENTRYPOINT ["/usr/bin/dumb-init", "--", "/usr/local/bin/entrypoint.sh"]