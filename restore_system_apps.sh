#!/bin/bash
set -euo pipefail
ROOT="${1:-/}"
BASE="$ROOT/System/Applications"
SNAP="/Users/maples/WorkBuddy/2026-11-25-09-14-51/before_modes.tsv"
cd "$BASE" || exit 1
APPS="Contacts FaceTime Home News Photos Podcasts TV"
for app in $APPS; do
  chflags -R nouchg "$app.app" 2>/dev/null || true
done
while IFS=$'\t' read -r mode flags path; do
  chmod "$mode" "$path"
done < "$SNAP"
for app in $APPS; do
  xattr -d com.apple.FinderInfo "$app.app" 2>/dev/null || true
done
echo RESTORE_DONE
