#!/bin/bash
set -euo pipefail
MNT="/Users/maples/rootmount"
echo "== 锁定状态检查 =="
for app in Contacts FaceTime Home News Photos Podcasts TV; do
  ls -ldO "$MNT/System/Applications/$app.app"
  xattr -l "$MNT/System/Applications/$app.app" || true
done
echo "== 创建新的启动快照 =="
bless --folder "$MNT/System/Library/CoreServices" --bootefi --create-snapshot
echo "SNAPSHOT_CREATED"
echo "请用命令 reboot 重启，或重启后再回来让我验证。"
