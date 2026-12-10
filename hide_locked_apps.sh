#!/bin/bash
set -euo pipefail
MNT="/Users/maples/rootmount"
cd "$MNT/System/Applications" || exit 1
APPS="Contacts Home News Photos Podcasts TV"
for app in $APPS; do
  chflags nouchg "$app.app"
  chflags hidden "$app.app"
  chflags uchg "$app.app"
done
echo HIDDEN_DONE
