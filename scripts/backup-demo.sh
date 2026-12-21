#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BACKUP_DIR=${1:-"$ROOT/backups"}
mkdir -p "$BACKUP_DIR"

if [ ! -f "$ROOT/demo-site/index.html" ] || [ ! -f "$ROOT/docker-compose.yml" ]; then
  echo "Run this script from a complete repository checkout." >&2
  exit 1
fi

for required in prometheus/prometheus.yml prometheus/alerts.yml blackbox/blackbox.yml alertmanager/alertmanager.example.yml; do
  if [ ! -f "$ROOT/$required" ]; then
    echo "Required file is missing: $required" >&2
    exit 1
  fi
done

stamp=$(date -u '+%Y%m%dT%H%M%SZ')
archive="$BACKUP_DIR/irk-demo-$stamp.tar.gz"
tmp_archive="$archive.tmp.$$"
tmp_checksum="$archive.sha256.tmp.$$"
trap 'rm -f "$tmp_archive" "$tmp_checksum"' EXIT HUP INT TERM

tar -czf "$tmp_archive" -C "$ROOT" \
  demo-site \
  docker-compose.yml \
  prometheus/prometheus.yml \
  prometheus/alerts.yml \
  blackbox/blackbox.yml \
  alertmanager/alertmanager.example.yml

if command -v sha256sum >/dev/null 2>&1; then
  checksum=$(sha256sum "$tmp_archive" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
  checksum=$(shasum -a 256 "$tmp_archive" | awk '{print $1}')
else
  echo "Install sha256sum or shasum to verify backups." >&2
  exit 1
fi

mv "$tmp_archive" "$archive"
printf '%s\n' "$checksum" > "$tmp_checksum"
mv "$tmp_checksum" "$archive.sha256"

echo "Backup created: $archive"
echo "SHA-256: $checksum"
echo "Included: demo-site and non-secret Compose/monitoring configuration."
echo "Excluded: .env, Telegram token, local Alertmanager config and Docker volumes."
