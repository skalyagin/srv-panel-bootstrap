#!/usr/bin/env bash
set -euo pipefail

REPO_OWNER="${1:-skalyagin}"
PRIVATE_REPO="${2:-srv-panel}"
TARGET_DIR="${3:-/var/www/srv-panel}"
KEY_PATH="$HOME/.ssh/id_ed25519_${PRIVATE_REPO}"
HOST_ALIAS="github-${PRIVATE_REPO}"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [ ! -f "$KEY_PATH" ]; then
  ssh-keygen -t ed25519 -C "vps-${PRIVATE_REPO}" -f "$KEY_PATH" -N ""
else
  echo "Ключ уже существует: $KEY_PATH"
fi

chmod 600 "$KEY_PATH"
chmod 644 "${KEY_PATH}.pub"

touch "$HOME/.ssh/config"
chmod 600 "$HOME/.ssh/config"

if ! grep -q "Host ${HOST_ALIAS}" "$HOME/.ssh/config"; then
  cat <<EOF >> "$HOME/.ssh/config"

Host ${HOST_ALIAS}
  HostName github.com
  User git
  IdentityFile ${KEY_PATH}
  IdentitiesOnly yes
EOF
fi

if ! grep -q "github.com" "$HOME/.ssh/known_hosts" 2>/dev/null; then
  ssh-keyscan -H github.com >> "$HOME/.ssh/known_hosts" 2>/dev/null || true
fi

echo ""
echo "=========================================="
echo "ПУБЛИЧНЫЙ SSH-КЛЮЧ ДЛЯ DEPLOY KEY:"
echo "=========================================="
cat "${KEY_PATH}.pub"
echo "=========================================="
echo ""
echo "1. Откройте на GitHub: https://github.com/${REPO_OWNER}/${PRIVATE_REPO}/settings/keys"
echo "2. Нажмите 'Add deploy key', вставьте ключ выше и сохраните."
echo "3. Затем выполните на сервере:"
echo "   mkdir -p \"$(dirname "$TARGET_DIR")\""
echo "   git clone git@${HOST_ALIAS}:${REPO_OWNER}/${PRIVATE_REPO}.git \"${TARGET_DIR}\""
echo "   cd \"${TARGET_DIR}\" && git pull"
