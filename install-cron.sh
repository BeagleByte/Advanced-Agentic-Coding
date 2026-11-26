#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CRON_LINE="0 3 * * * cd ${DIR} && docker compose build --pull && docker compose up -d --force-recreate"

if crontab -l 2>/dev/null | grep -Fq -- "${CRON_LINE}"; then
  echo "daily rebuild cron already installed"
  exit 0
fi

(crontab -l 2>/dev/null || true; printf '%s\n' "${CRON_LINE}") | crontab -
echo "installed daily rebuild at 03:00:"
crontab -l | grep -F -- "${CRON_LINE}"
