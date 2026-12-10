#!/bin/bash
set -euo pipefail
MNT="/Users/maples/rootmount"
SNAP="/Users/maples/WorkBuddy/2026-11-25-09-14-51/before_modes.tsv"
cd "$MNT/System/Applications" || exit 1
chflags -R nouchg FaceTime.app
grep -F 'FaceTime.app' "$SNAP" | while IFS=$'\t' read -r mode flags path; do
  chmod "$mode" "$path"
done
xattr -d com.apple.FinderInfo FaceTime.app 2>/dev/null || true
echo FACETIME_RESTORED
