#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-}"
case "$ACTION" in
    reboot)
        LABEL="Saving session & Rebooting..."
        POWER_CMD="systemctl reboot"
        ;;
    poweroff|shutdown)
        LABEL="Saving session & Shutting down..."
        POWER_CMD="systemctl poweroff"
        ;;
    *)
        echo "Usage: $0 <reboot|poweroff>" >&2
        exit 1
        ;;
esac

HYPR_PERSIST="${HOME}/.cargo/bin/hypr-persist"
CACHE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}"
FLAG_FILE="${CACHE_DIR}/hypr-restore-next"
SESSION_NAME="dualboot"

mkdir -p "$CACHE_DIR"

# Count currently open windows; if desktop is empty, proceed with normal power action.
CLIENT_COUNT="$(hyprctl clients -j 2>/dev/null | python3 -c 'import sys, json; print(len(json.load(sys.stdin)))' 2>/dev/null || echo 0)"

if [ "$CLIENT_COUNT" -gt 0 ]; then
    if ! "$HYPR_PERSIST" save "$SESSION_NAME"; then
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u critical "Hyprland Session" "Gagal menyimpan session; $ACTION dibatalkan."
        fi
        exit 1
    fi
    touch "$FLAG_FILE"
else
    rm -f "$FLAG_FILE"
fi

if command -v hyprshutdown >/dev/null 2>&1; then
    exec hyprshutdown -t "$LABEL" --post-cmd "$POWER_CMD"
fi

# Fallback when hyprshutdown is not installed: ask open windows to close gracefully
# so browsers/editors can flush tabs & state before reboot/poweroff.
ADDRS="$(hyprctl clients -j 2>/dev/null | python3 -c 'import sys, json; [print(c["address"]) for c in json.load(sys.stdin) if c.get("address")]' 2>/dev/null || true)"
for addr in $ADDRS; do
    hyprctl dispatch "hl.dsp.window.close({ window = \"address:${addr}\" })" >/dev/null 2>&1 \
        || hyprctl dispatch "closewindow address:${addr}" >/dev/null 2>&1 \
        || true
done

# Wait briefly (up to 4s) for windows to finish closing cleanly.
for _ in $(seq 1 16); do
    REMAINING="$(hyprctl clients -j 2>/dev/null | python3 -c 'import sys, json; print(len(json.load(sys.stdin)))' 2>/dev/null || echo 0)"
    if [ "$REMAINING" -eq 0 ]; then
        break
    fi
    sleep 0.25
done

exec $POWER_CMD
