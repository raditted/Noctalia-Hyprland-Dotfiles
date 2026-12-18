#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}"
FLAG_FILE="${CACHE_DIR}/hypr-restore-next"
LOG_FILE="${CACHE_DIR}/hypr-restore.log"
HYPR_PERSIST="${HOME}/.cargo/bin/hypr-persist"
SESSION_NAME="dualboot"

if [ ! -f "$FLAG_FILE" ]; then
    exit 0
fi

# Consume the one-shot marker immediately so normal future boots stay clean.
rm -f "$FLAG_FILE"

# Give Noctalia, portals, and UWSM session services a brief moment to settle.
sleep 1.5

exec "$HYPR_PERSIST" -v restore "$SESSION_NAME" >"$LOG_FILE" 2>&1
