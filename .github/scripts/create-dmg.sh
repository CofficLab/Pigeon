#!/bin/bash
set -euo pipefail

# Build a compressed DMG containing the app and an /Applications shortcut.
# Usage: create-dmg.sh APP_PATH OUTPUT_PATH [VOLUME_NAME]

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 APP_PATH OUTPUT_PATH [VOLUME_NAME]" >&2
  exit 2
fi

APP_PATH="$1"
OUTPUT_PATH="$2"
VOLUME_NAME="${3:-$(basename "$APP_PATH" .app)}"

[[ -d "$APP_PATH" ]] || { echo "App not found: $APP_PATH" >&2; exit 1; }

OUTPUT_DIR="$(dirname "$OUTPUT_PATH")"
mkdir -p "$OUTPUT_DIR"

WORK_DIR="$(mktemp -d "${RUNNER_TEMP:-/tmp}/pigeon-dmg.XXXXXX")"
STAGING_DIR="$WORK_DIR/staging"
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$STAGING_DIR"
ditto "$APP_PATH" "$STAGING_DIR/$(basename "$APP_PATH")"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$OUTPUT_PATH"
hdiutil create \
  -volname "$VOLUME_NAME" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$OUTPUT_PATH" >/dev/null

hdiutil verify "$OUTPUT_PATH" >/dev/null
echo "Created DMG: $OUTPUT_PATH"
