#!/bin/bash
set -euo pipefail
P="/Users/maples/Pictures/Photos Library.photoslibrary"
SNAP="/Users/maples/WorkBuddy/2026-11-25-09-14-51/before_photos_library.tsv"
chflags -R nouchg "$P"
while IFS=$'\t' read -r mode flags path; do
  chmod "$mode" "$path"
done < "$SNAP"
xattr -d com.apple.FinderInfo "$P" 2>/dev/null || true
echo PHOTOS_LIBRARY_RESTORED
