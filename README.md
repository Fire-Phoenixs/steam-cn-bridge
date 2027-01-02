# Steam CN Bridge

让你在 **Steam 游戏库** 里直接点击“开始游戏”，启动你电脑上已经装好的 **《明日方舟：终末地》** 和 **《异环》国服客户端**——不用重新下载国际服、不用换区服账号，就能同时获得 Steam 游玩时长统计、好友状态、`Shift+Tab` 叠加层和 `F12` 截图。

> **非官方工具，也不切换服务器。** 账号、角色进度、充值和游戏更新仍走国服官方客户端。使用前请先阅读下方的「Steam 区服前提」和「风险说明」。

本工具整合了两个开源 MIT 上游适配器，并统一在一个 Windows 窗口里管理（原许可证保留在 [licenses/](licenses)）：

- [SoledadAki/endfield-steam-bridge](https://github.com/SoledadAki/endfield-steam-bridge)（终末地基线 v0.3.4；本仓库改为仅拉起鹰角启动器，由玩家手动点击开始）
- [Joefixture/nte-steam-bridge](https://github.com/Joefixture/nte-steam-bridge)（异环 v0.1.0，保留 `NTEGame.exe` 启动器与 OneSDK 管道）

## 支持的游戏

| 游戏 | Steam AppID | 启动方式 |
| --- | --- | --- |
| 明日方舟：终末地 | `4732690` | 拉起并保留鹰角启动器，由玩家手动点击“开始游戏”；游戏退出后自动收尾 |
| 异环 | `4706890`（港台/亚区）、`4508340`（国际） | 显示并保留异环启动器，由玩家点击开始；游戏退出后自动收尾 |

两款游戏的配置、备份和计划任务彼此独立（存放在 `%LOCALAPPDATA%\SteamCnBridge\endfield` 与 `neverness`），**可以同时启用、互不影响**。

## 使用前必看：Steam 区服前提

本工具只是在本地把 Steam 条目标记为“已安装”并转接启动，**不会授予游戏许可，也无法绕过 Steam 锁区**。只有你的 Steam 账号库里拥有对应免费条目时，才能使用。

| AppID | 商店条目 | 中国区 (`cn`) | 香港区 (`hk`) | 美国区 (`us`) |
| --- | --- | --- | --- | --- |
| `4732690` | Arknights: Endfield / 明日方舟：终末地 | 不可见 | 免费可入库 | 免费可入库 |
| `4706890` | Neverness to Everness / 異環（港台/亚区） | 不可见 | 免费可入库 | 不可见 |
| `4508340` | NTE: Neverness to Everness（国际服） | 不可见 | 不可见 | 免费可入库 |

简单说：国区账号无法把这两款加入库；香港区可同时入库终末地 + `4706890`，美国区可同时入库终末地 + `4508340`。**只需免费入库，不用下载国际服。**（请按 Steam 真实区服规则使用有资格的账号。）

## 快速上手

系统要求：**Windows 10 / 11 x64**（自带 .NET Framework 4.8）。目前可从源码构建使用（见下方构建命令）。

1. 在 Steam 中将对应的游戏条目免费加入库（不要点下载）。
2. 确保已安装并能正常登录国服客户端，然后**先退出游戏和官方启动器**（包括托盘残留）。
3. 以**管理员身份**运行 `SteamCnBridge.exe`。
4. 在「终末地」或「异环」标签页核对检测到的 Steam 账号、启动器和游戏路径，点击 **一键载入国服**（工具会自动重启 Steam）。
5. 之后在 Steam 游戏库里正常点击 **开始游戏**：
   - 会弹出对应的官方启动器，请在启动器内手动点击开始（游戏期间不要关闭启动器）。
   - 如果 Steam 提示游戏需要更新，**不要在 Steam 点下载**——国服更新照常在官方启动器内完成，然后点工具里的 **同步游戏更新**。
6. 想恢复原状时，退出游戏与启动器，在对应标签页点击 **撤回载入国服**。

<details>
<summary>工作原理、命令行排障与源码构建</summary>

### 工作原理

1. 备份原始 `steamapps/appmanifest_<AppID>.acf`，在独立桥接目录放入入口 EXE，并写入 Steam 缓存的清单信息。
2. 从 Steam 点击开始时，入口 EXE 通过各自独立的 `HighestAvailable` 计划任务拉起辅助进程，加载 Steam 自带的 `GameOverlayRenderer64.dll`，再打开真正的国服启动器。
3. 辅助进程会盯住真正的游戏进程，让 Steam 保持计时、好友状态与叠加层；游戏退出后再一并清理本轮启动器。
4. 点击 **撤回载入国服** 会恢复原始安装记录并清理计划任务。

（终末地不会注入 CDP 或自动点击开始，而是保留鹰角启动器直至游戏退出；异环则因 `NTEGame.exe` 的命名管道维持 OneSDK 自动登录，同样必须保留启动器。）

### 命令行参数（排障用）

```powershell
.\SteamCnBridge.exe --profile endfield --diagnose .\diag.json
.\SteamCnBridge.exe --profile neverness --metadata .\meta.json
.\SteamCnBridge.exe --profile endfield --enable .\progress.json
.\SteamCnBridge.exe --profile neverness --restore .\progress.json
```

`--diagnose` 为只读检查，可确认客户端路径、Steam 账号是否拥有对应条目及当前安装状态。

### 从源码构建与测试

```powershell
pwsh -NoProfile -File .\build.ps1    # 输出 dist\BridgeHost.exe + dist\SteamCnBridge.exe
pwsh -NoProfile -File .\test.ps1     # 打包校验 + 终末地 / 异环 / 启动按钮离线测试
pwsh -NoProfile -File .\package.ps1  # 打包 dist\SteamCnBridge-<version>-win-x64.zip
```

</details>

## 风险与已知限制

- **非官方方案，请自行评估风险**：修改 Steam 本地安装记录、提权计划任务和加载叠加层 DLL 均不受 Valve 或游戏厂商官方支持，反作弊策略变更可能导致失效或账号风险。
- **切勿让 Steam 下载国际服**：桥接仅备份小型清单，不备份游戏本体；切换区服或官服/B服前，请先退出游戏并 **撤回载入国服**。
- **管理员权限**：管理器与辅助任务需要管理员权限，建议仅从可信来源获取或自行从源码构建。
- **MaaEnd 共存问题**：终末地适配器保留了上游已知问题（issue #13，占位 `Endfield.exe` 可能干扰 MaaEnd 识别 UID）；同时使用 MaaEnd 的玩家请先查阅上游 issue。
- **部分环境限制**：如果同时运行 Wallpaper Engine（Steam AppID `431960`），终末地后台自动同步可能会把它误判为“正在运行其他游戏”而暂缓，手动点击 **同步游戏更新** 不受影响。
- **验证状态**：离线构建、打包校验及全部回归测试已通过；终末地已改为纯启动器手动模式以避免触发“请用官方启动器启动游戏”的校验提示，实机从 Steam 启动与叠加层体验请以你本地环境为准。

## 许可与致谢

本项目代码采用 **MIT** 协议，见 [LICENSE](LICENSE)；上游版权与许可信息见 [NOTICE.md](NOTICE.md) 和 [licenses/](licenses/)。游戏名称、商标与界面背景图归各自权利人所有，不在代码许可范围内。
