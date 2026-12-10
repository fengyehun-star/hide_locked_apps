#!/bin/bash
set -euo pipefail
ROOT="${1:-/}"
BASE="$ROOT/System/Applications"
cd "$BASE" || exit 1
APPS="Contacts FaceTime Home News Photos Podcasts TV"
LOCKHEX="0000000000004000000000000000000000000000000000000000000000000000"
for app in $APPS; do
  p="$app.app"
  chflags -R nouchg "$p" 2>/dev/null || true
  find "$p" -type d -exec chmod 500 {} +
  find "$p" -type f -exec chmod 400 {} +
  xattr -wx com.apple.FinderInfo "$LOCKHEX" "$p"
  chflags -R uchg "$p"
done
echo LOCK_DONE
