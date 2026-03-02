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

# Start SSHD in background.
/usr/sbin/sshd -D -e &

# Optional web apps: ttyd for direct TUI + filebrowser for upload/download.
if [[ "${OPENCLAW_WEB_ENABLE:-true}" == "true" ]]; then
  WEB_TTYD_PORT="${OPENCLAW_WEB_TTYD_PORT:-7681}"
  WEB_FILES_PORT="${OPENCLAW_WEB_FILES_PORT:-8080}"

  su -s /bin/bash claw -c "ttyd --writable --interface 0.0.0.0 --port ${WEB_TTYD_PORT} /usr/local/bin/openclaw-tui-shell" &

  if [[ "${OPENCLAW_FILEBROWSER_NOAUTH:-false}" == "true" ]]; then
    su -s /bin/bash claw -c "filebrowser -a 0.0.0.0 -p ${WEB_FILES_PORT} -r /workspace -d /home/claw/.filebrowser.db --noauth" &
  else
    FB_USER="${OPENCLAW_FILEBROWSER_USER:-claw}"
    FB_PASS="${OPENCLAW_FILEBROWSER_PASSWORD:-claw}"
    su -s /bin/bash claw -c "filebrowser config init -d /home/claw/.filebrowser.db >/dev/null 2>&1 || true"
    su -s /bin/bash claw -c "filebrowser users add ${FB_USER} ${FB_PASS} --perm.admin -d /home/claw/.filebrowser.db >/dev/null 2>&1 || filebrowser users update ${FB_USER} --password ${FB_PASS} -d /home/claw/.filebrowser.db >/dev/null 2>&1 || true"
    su -s /bin/bash claw -c "filebrowser -a 0.0.0.0 -p ${WEB_FILES_PORT} -r /workspace -d /home/claw/.filebrowser.db" &
  fi
fi

wait -n
exit $?