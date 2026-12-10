#!/bin/bash
# 重新隐藏 6 个被封锁的系统应用（Apple Silicon / macOS 27）
# 用途：11-25 加的 hidden 标志丢失后，恢复隐藏。仅加 hidden，不改动 500/400 权限与 uchg 封锁。
# 前置：SIP 与 Authenticated Root 已 disabled（本机当前状态已满足）
# 用法：sudo ./rehide_locked_apps.sh
set -euo pipefail

MNT="/Users/maples/rootmount"
APPS="Contacts Home News Photos Podcasts TV"

# 1) 挂载底层系统卷（Apple Silicon 不能 mount -uw /，必须挂底层卷到临时目录）
echo "== 挂载底层系统卷到 $MNT =="
mkdir -p "$MNT"
# 找到系统卷的设备名（去掉快照的 s1 后缀）；例如 /dev/disk3s3s1 -> /dev/disk3s3
SYS_DEV=$(diskutil info / | awk -F': *' '/Device Node/{gsub(/s1$/,"",$2); print $2; exit}')
echo "系统卷设备: $SYS_DEV"
mount -o nobrowse -t apfs "$SYS_DEV" "$MNT"

# 2) 加 hidden（保留 uchg 与权限不变）
echo "== 重新加 hidden 标志 =="
cd "$MNT/System/Applications"
for app in $APPS; do
  chflags nouchg "$app.app"
  chflags hidden "$app.app"
  chflags uchg "$app.app"
done

# 3) 验证
echo "== 验证标志（应显示 restricted,uchg,hidden）=="
for app in $APPS; do
  ls -ldO "$app.app"
done

# 4) 生成新的启动快照（Apple Silicon 用 bless --mount）
echo "== 创建新启动快照 =="
bless --mount "$MNT" --bootefi --create-snapshot
echo "SNAPSHOT_CREATED"

echo "完成。请执行 'sudo reboot' 重启后，再检查启动台/Apps 视图中图标是否消失。"
