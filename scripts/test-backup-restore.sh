#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT HUP INT TERM

mkdir -p "$WORK/source"
cp -R "$ROOT/demo-site" "$WORK/source/"
cp "$ROOT/docker-compose.yml" "$WORK/source/"
mkdir -p "$WORK/source/prometheus" "$WORK/source/blackbox" "$WORK/source/alertmanager"
cp "$ROOT/prometheus/prometheus.yml" "$ROOT/prometheus/alerts.yml" "$WORK/source/prometheus/"
cp "$ROOT/blackbox/blackbox.yml" "$WORK/source/blackbox/"
cp "$ROOT/alertmanager/alertmanager.example.yml" "$WORK/source/alertmanager/"

mkdir -p "$WORK/source/scripts"
cp "$ROOT/scripts/backup-demo.sh" "$ROOT/scripts/restore-demo.sh" "$WORK/source/scripts/"
BACKUP="$WORK/backups"
(
  cd "$WORK/source"
  sh scripts/backup-demo.sh "$BACKUP"
)
ARCHIVE=$(find "$BACKUP" -type f -name 'irk-demo-*.tar.gz' | head -n 1)
[ -n "$ARCHIVE" ]

(
  cd "$WORK/source"
  sh scripts/restore-demo.sh "$ARCHIVE" "$WORK/restored"
)

diff -ru "$WORK/source/demo-site" "$WORK/restored/demo-site"
cmp "$WORK/source/docker-compose.yml" "$WORK/restored/docker-compose.yml"
cmp "$WORK/source/prometheus/prometheus.yml" "$WORK/restored/prometheus/prometheus.yml"
cmp "$WORK/source/prometheus/alerts.yml" "$WORK/restored/prometheus/alerts.yml"
cmp "$WORK/source/blackbox/blackbox.yml" "$WORK/restored/blackbox/blackbox.yml"
cmp "$WORK/source/alertmanager/alertmanager.example.yml" "$WORK/restored/alertmanager/alertmanager.example.yml"

echo "PASS: backup checksum and restore content verification."
