#!/bin/sh
set -eu

if [ "${OPENCHAMBER_DISABLE_AUTOUPDATE:-0}" != "1" ]; then
  echo "[entrypoint] updating superpowers skills..."
  git -C /opt/superpowers pull --ff-only >/dev/null 2>&1 \
    || echo "[entrypoint] warning: superpowers update failed, continuing with the bundled copy" >&2

  if command -v opencode >/dev/null 2>&1; then
    echo "[entrypoint] upgrading opencode CLI..."
    opencode upgrade >/dev/null 2>&1 \
      || echo "[entrypoint] warning: opencode upgrade failed, continuing" >&2
  fi
fi

exec sh /home/openchamber/openchamber-entrypoint.sh "$@"
