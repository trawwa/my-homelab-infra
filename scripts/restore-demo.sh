#!/bin/sh
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: $0 BACKUP.tar.gz [DESTINATION]" >&2
  exit 2
fi

ARCHIVE=$1
DESTINATION=${2:-"./restore-check"}

case "$ARCHIVE" in
  /*) ;;
  *) ARCHIVE="$(pwd)/$ARCHIVE" ;;
esac
case "$DESTINATION" in
  /*) ;;
  *) DESTINATION="$(pwd)/$DESTINATION" ;;
esac

if [ ! -f "$ARCHIVE" ] || [ ! -f "$ARCHIVE.sha256" ]; then
  echo "Backup archive or its .sha256 sidecar is missing." >&2
  exit 1
fi
if [ -e "$DESTINATION" ]; then
  echo "Destination already exists; refusing to overwrite: $DESTINATION" >&2
  exit 1
fi

expected=$(cat "$ARCHIVE.sha256")
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$ARCHIVE" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
  actual=$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')
else
  echo "Install sha256sum or shasum to verify backups." >&2
  exit 1
fi

if [ "$expected" != "$actual" ]; then
  echo "Checksum mismatch; refusing to restore." >&2
  exit 1
fi

# Accept only the known demo payload; reject absolute and parent-traversal paths.
tar -tzf "$ARCHIVE" | while IFS= read -r entry; do
  case "$entry" in
    /*|..|../*|*/../*|*/..) echo "Unsafe archive path: $entry" >&2; exit 1 ;;
  esac
  case "$entry" in
    demo-site|demo-site/*|docker-compose.yml|prometheus|prometheus/*|blackbox|blackbox/*|alertmanager|alertmanager/alertmanager.example.yml) ;;
    *) echo "Unexpected archive entry: $entry" >&2; exit 1 ;;
  esac
done

parent=$(dirname "$DESTINATION")
mkdir -p "$parent"
tmpdir=$(mktemp -d "$parent/.irk-restore.XXXXXX")
trap 'rm -rf "$tmpdir"' EXIT HUP INT TERM
mkdir "$tmpdir/payload"
tar -xzf "$ARCHIVE" -C "$tmpdir/payload"

for required in demo-site/index.html docker-compose.yml prometheus/prometheus.yml prometheus/alerts.yml blackbox/blackbox.yml alertmanager/alertmanager.example.yml; do
  if [ ! -f "$tmpdir/payload/$required" ]; then
    echo "Backup is incomplete; missing: $required" >&2
    exit 1
  fi
done

mv "$tmpdir/payload" "$DESTINATION"
echo "Restore extracted and verified at: $DESTINATION"
echo "This is a non-destructive restore to a new directory; the running stack was not changed."
