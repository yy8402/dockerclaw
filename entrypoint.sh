#!/usr/bin/env bash
set -euo pipefail

# Generate host keys on first run.
ssh-keygen -A

# Optional password auth. Default password: claw
if [[ -n "${SSH_PASSWORD:-}" ]]; then
  echo "claw:${SSH_PASSWORD}" | chpasswd
else
  echo "claw:claw" | chpasswd
fi

# Optional authorized key injection.
if [[ -n "${SSH_AUTHORIZED_KEY:-}" ]]; then
  install -d -m 700 -o claw -g claw /home/claw/.ssh
  printf '%s\n' "${SSH_AUTHORIZED_KEY}" > /home/claw/.ssh/authorized_keys
  chown claw:claw /home/claw/.ssh/authorized_keys
  chmod 600 /home/claw/.ssh/authorized_keys
fi

# Note: model/provider config schema varies by OpenClaw version.
# We avoid hard-failing here; credentials/model are passed via env in openclaw-tui-shell.

exec /usr/sbin/sshd -D -e