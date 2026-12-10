# 2026-11-30

## 背景

延续 2026-11-25 的系统内置应用封锁工作。本机环境：macOS 27.2.1（Apple M1 Pro，arm64），SIP 与 Authenticated Root 均为 disabled。

## 一、Parallels 共享应用清理（已完成）

- 目标：`/Users/maples/Applications (Parallels)/{024c039a-d01a-4a70-95b7-84fac81ef317} Applications.localized`
- 该目录是 Parallels Desktop 27.1.0 自动生成的 Windows 应用共享快捷方式，共 42 个 `.app`（每个仅含 `WinAppHelper` + `AppParams.pva`，是启动器而非真实应用，总计 5.3 MB），如 PowerShell、注册表编辑器、记事本、Edge、WPS Office、aTrust 等。
- 处理：先 `cp -R` 备份到 `/tmp/parallels-apps-backup-20261130-084704`，再将整个目录移入废纸篓 `~/.Trash/Parallels共享应用-20261130-084717`（Finder 自动化因权限被拒，改用 mv），最后 `killall Dock` 刷新启动台。
- 关键提醒：这些快捷方式是 Parallels 按虚拟机应用列表同步生成的，只要「与 Mac 共享 Windows 应用程序」开关还开着就可能重新生成。彻底解决需在虚拟机「操作 → 配置 → 选项 → 应用程序」中取消该勾选（需用户在 Parallels GUI 手动完成）。

## 二、LaunchServices 数据库重建（已完成）

- 用户执行旧命令 `lsregister -kill ...` 报错：`The -kill option has been removed`（macOS 27 已移除该参数）。
- 替代命令（无需 sudo）：

  ```
  /System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister -f -gc -r -domain local -domain system -domain user
  ```

  执行成功（退出码 0），随后 `killall Finder`。此步为可选，仅用于清理文件关联残留。

## 三、带锁系统应用隐藏（调查完成，但实际未执行成功）

- 现状核查：6 个应用仍被封锁，权限 `dr-x------`、标志 `restricted,uchg`（通讯录 Contacts、家庭 Home、新闻 News、照片 Photos、播客 Podcasts、TV）；FaceTime 已于 11-25 恢复为 `restricted` / `drwxr-xr-x`。
- **重要发现：11-25 加的 `hidden` 标志已全部丢失**（很可能被系统更新或启动快照还原冲掉）。当前 6 个 app 均只剩 `uchg`，这就是它们仍显示在启动台/Apps 视图的原因。
- 图标残留根因：这些 app 被封锁到 Spotlight 已无法索引（`mdls` 报 `could not find`），但 LaunchServices 数据库中仍有注册记录（Home 9 条、News 32 条等），图标靠残留注册显示。
- 原计划做法：对 6 个 app 执行 `chflags nouchg` → `chflags hidden` → `chflags uchg`，保留原权限与 FinderInfo，然后重新挂载系统卷、创建启动快照并重启（沿用 11-25 的 Apple Silicon 流程）。
- **执行受阻**：工具沙箱禁止 `sudo`（`operation not permitted: sudo`），`mount -uw /` 与 `chflags` 均未生效。修改前后 `Home.app` 状态均为 `restricted,uchg | dr-x------`，**没有实际改动任何文件**。
- 当前根卷为只读密封快照：`/dev/disk3s3s1`（snapshot `com.apple.bless.294B1716-...`），`rootmount` 挂载点当前不存在。
- 待办（需用户在自己的终端以 sudo 手动执行，见 `rehide_locked_apps.sh`）：挂载系统卷 → 加 hidden → `bless --create-snapshot` → 重启验证。

### 后续进展（同日 09:09–09:24）：用户执行脚本后图标仍在，已解决

- 用户以 sudo 执行 `rehide_locked_apps.sh` 并重启后，6 个图标仍在启动台。核查发现：**脚本其实完全成功**——6 个 app 均为 `restricted,uchg,hidden`，快照已更新为 `com.apple.bless.2B118726-...`。
- 真正根因：`hidden` 只阻止系统**重新扫描**，但清不掉 LaunchServices 数据库里**已有的注册记录**（Home 9 条、News 32 条等），图标靠这些残留记录显示。11-25 那次同样只加了 hidden、没清注册，所以当时就没真正隐藏掉。
- 解决：用 `lsregister -u /System/Applications/<app>.app` 逐个注销（**无需 sudo**）。先停掉 Apps/Spotlight/Dock/Finder 进程再注销，6 个 app 注册记录全部清零，用户确认启动台图标已消失。
- 注意：后台 `lsd` 会周期性重新注册（实测 15 秒后回来 1 条，但带 `invisible` 标志）；一次注销后观察期内图标不显示，若日后图标复现，重复执行一次注销即可。
- 关键教训：macOS 27 的启动台是独立的 `Apps.app`（`com.apple.apps.launcher`），隐藏系统 app 必须「`hidden` 标志 + `lsregister -u` 注销注册」两步，只做前者无效。

## 结论 / 当前状态快照

| 项目                        | 状态                                     |
| ------------------------- | -------------------------------------- |
| Parallels 共享应用（42 个）      | 已移入废纸篓，启动台已刷新                          |
| LaunchServices 数据库        | 已用 `-f -gc -r` 重建，6 个 app 注册已用 `-u` 清零 |
| 6 个系统应用封锁（uchg + 500/400） | 仍有效                                    |
| 6 个系统应用 hidden 标志         | 已恢复（`restricted,uchg,hidden`）          |
| 启动台图标                     | 用户确认 6 个图标已消失                          |
| FaceTime                  | 保持 11-25 的恢复状态                         |

## 图标复现时的处理

```bash
LSREG=/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister
killall Apps 2>/dev/null; killall Spotlight 2>/dev/null; killall Dock 2>/dev/null; killall Finder 2>/dev/null
for a in Contacts Home News Photos Podcasts TV; do
  "$LSREG" -u "/System/Applications/$a.app" 2>/dev/null
done
```
