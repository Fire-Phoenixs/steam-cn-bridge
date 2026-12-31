# Steam CN Bridge

把已有的《明日方舟：终末地》和《异环》**国服客户端**接入 Steam 游戏库的统一 Windows 工具：从 Steam 点“开始游戏”，仍运行国服客户端，同时获得 Steam 游玩时长、好友状态、Shift+Tab 叠加层和 F12 截图。

本仓库把两个上游适配器合进同一个管理程序：

 - [SoledadAki/endfield-steam-bridge](https://github.com/SoledadAki/endfield-steam-bridge) **v0.3.4**（终末地官服/B服基线；本仓库改为只打开鹰角启动器，由玩家手动开始）
 - [Joefixture/nte-steam-bridge](https://github.com/Joefixture/nte-steam-bridge) **v0.1.0**（异环国服，保留 `NTEGame.exe` 启动器与 OneSDK 管道）

两套适配器均为 MIT 协议，原许可证保留在 [licenses/](licenses) 并嵌入发行 EXE。

 > **上游动态（2026-12-31 核查）**：终末地上游 Releases 仍是 v0.3.4，但 v0.3.4 标签已指向 12-29 的最新 `main`（`7a068df`），新增的只是“识别明日方舟 B 服独立启动器”（PR #19 / issue #9），不涉及终末地官方启动器校验或自动开始；异环上游仍停在 v0.1.0，无新提交。上游 issue 里没有“请用官方启动器启动游戏”的现成修复；本仓库只支持终末地 + 异环，不引入明日方舟支持。

> **不是官方功能，也不切换服务器。** 桥接只改变 Steam 的本地启动与计时入口；账号、角色进度、充值和资源更新仍走国服。使用前请阅读下面的“风险与限制”。星穹铁道和原神目前不在 Steam，未包含在本工具中。

## 支持情况

| 游戏 | 适配器 | Steam 条目 | 国服启动方式 |
|---|---|---|---|
 | 明日方舟：终末地 | Endfield（上游 v0.3.4，本地修改为启动器手动模式） | 4732690 | 只打开并保留鹰角启动器，由玩家自己点“开始游戏”；游戏退出后收尾 |
| 异环 | Neverness（上游 v0.1.0 移植） | 4706890（港台/亚区）、4508340（国际） | 显示并保留异环启动器，由它点击开始；游戏退出后收尾 |

两套状态彼此隔离：`%LOCALAPPDATA%\SteamCnBridge\endfield` 与 `%LOCALAPPDATA%\SteamCnBridge\neverness`，各有自己的 Steam 清单、备份、运行时配置和计划任务。**可以同时载入两款游戏**，在 Steam 库里各点各的开始按钮。

## 原理（为什么用官方条目会出现 Steam 时长与叠加层）

1. 备份对应游戏的 `steamapps/appmanifest_<AppID>.acf`，在独立目录 `steamapps/common/<BridgeFolder>` 放桥接入口 EXE（终末地为 `Endfield Steam CN Bridge`，异环为 `NTE Steam CN Bridge`），再写入 Steam 缓存的官方 BuildID 与 Depot 清单。
2. 从 Steam 启动时，Steam 以官方 AppID 运行桥接入口，并下发 `SteamAppId` / `SteamGameId` 等环境变量。
3. 桥接入口是普通权限；它通过每个游戏各自的 `HighestAvailable` 计划任务拉起提权辅助进程，加载 Steam 自带的 `GameOverlayRenderer64.dll`，再启动真正的国服启动器。
4. 桥接跟踪真正游戏进程：游戏在运行，Steam 就认为该官方 AppID 在运行，从而计时、显示好友状态、允许叠加层与截图。游戏退出后结束本轮会话并清理启动器。
5. “撤回载入国服”会恢复原安装记录并删除自己的计划任务；下载国际服或 Steam 更新时可用“同步游戏更新”重建正确清单。

 两款现在都保留官方启动器并交给玩家点击“开始游戏”：**终末地**不再开启 Qt 调试端口/CDP，也不自动点开始或在游戏窗口稳定后提前杀启动器，游戏运行期间一直保留鹰角启动器、等游戏退出或 Steam 停止本轮后才清理；**异环**依赖 `NTEGame.exe` 的命名管道维持 OneSDK 自动登录，所以必须保留异环启动器并让它保持可交互。异环的启动 EXE 还可能位于 Steam 元数据的嵌套子目录（如 `NTETW\NTETWLauncher.exe`），安装服务按元数据的相对路径创建与校验。

## Steam 区服前提（重要）

本工具只伪造 Steam 的本地“已安装”状态用于启动已有国服客户端，**不会授予游戏许可，也不能绕过 Steam 区服限制**。载入按钮只有在当前 Steam 账号拥有对应条目时才可用。

2026-12-24 对 Steam 商店 `appdetails` 接口的实测：

| AppID | 商店标题 | 中国区 `cc=cn` | 香港区 `cc=hk` | 美国区 `cc=us` |
|---|---|---|---|---|
| 4732690 | Arknights: Endfield / 明日方舟：终末地 | 不可见 | 免费可入库 | 免费可入库 |
| 4706890 | Neverness to Everness / 異環（港台/亚区） | 不可见 | 免费可入库 | 不可见 |
| 4508340 | NTE: Neverness to Everness（国际服条目） | 不可见 | 不可见 | 免费可入库 |

也就是说：**国区钱包的 Steam 账号无法把这两款加入库**；香港区账号可同时入库终末地与 4706890，美国区账号可同时入库终末地与 4508340。请按 Steam 的真实区服规则使用有资格的账号，不要用代理伪装地区。只入库、不用下载国际服。若商店搜索有结果但页面不可用，以 `appdetails` 的 `success` 与客户端实际入库结果为准。

可用下面的只读诊断确认当前账号：`Account.Known` 应为 true、`Account.Owned`（异环看 `OwnedAppIds` 非空）应为 true。本项目实测机器上的账号 `FirePhoenix` 在 2026-12-24 晚已切换到香港区并免费入库两款，重新诊断结果两款均为 `Owned=true`；实机启动与计时验证见下方“当前验证状态”。

## 使用

> 需要 Windows 10/11 x64 与 .NET Framework 4.8（系统自带）。当前是开发版，优先从源码构建；Release 打包可用 `package.ps1`。

1. 登录 Steam，把《明日方舟：终末地》和《异环》（能看到的区服条目）**免费加入库**，不需要下载国际服。
2. 安装并登录对应的国服客户端；首次从一个干净的启动器状态开始（退出游戏与启动器）。
3. 以管理员身份运行 `SteamCnBridge.exe`（或从 Release 解压后运行）。
4. 在“终末地”或“异环”标签确认检测到的 Steam 账号、启动器与客户端路径，点击 **一键载入国服**。工具会正常退出并重启 Steam。
5. Steam 重启后从游戏库点击对应游戏开始：
    - 终末地：会打开鹰角启动器，**在启动器里自己点“开始游戏”**（工具不会替你点，也不会在游戏启动后自动关闭启动器）；若有更新请在启动器内完成。
    - 异环：会显示异环启动器，点击开始；游戏期间请勿手动退出启动器。
    - 启动前如果对应启动器已经在运行（包括托盘残留），请先退出它再在 Steam 点“开始游戏”，桥接会接管本轮启动器的收尾。
6. 游戏更新后如 Steam 提示更新，**不要在 Steam 下载**；先点 **同步游戏更新**（或让后台守护处理），国服更新仍走官方启动器。
7. 想恢复原状时退出游戏和启动器，在对应标签点 **撤回载入国服**。

每个标签底部的“安装备份”打开该游戏的数据目录；原始 `.acf`、托管清单与运行时状态都在其中。中心窗口标题栏的版本是统一工具版本；标签内的小版本号是各适配器跟随的上游版本。

### 命令行（开发与排障）

统一 EXE 可用 `--profile endfield|neverness` 转发给指定适配器的原有命令：

```powershell
.\SteamCnBridge.exe --profile endfield --diagnose .\diag.json
.\SteamCnBridge.exe --profile neverness --metadata .\meta.json
.\SteamCnBridge.exe --profile endfield --enable .\progress.json
.\SteamCnBridge.exe --profile neverness --restore .\progress.json
```

`--diagnose` 只读，输出客户端检测、Steam 账号拥有状态与现有安装记录。

## 构建与测试

```powershell
pwsh -NoProfile -File .\build.ps1    # dist\BridgeHost.exe + dist\SteamCnBridge.exe
pwsh -NoProfile -File .\test.ps1     # 打包校验 + 终末地 207 项 + 异环 88 项 + 启动按钮 34 项
pwsh -NoProfile -File .\package.ps1  # dist\SteamCnBridge-<version>-win-x64.zip 与 source zip
```

- 源码按命名空间隔离：`src/Endfield`（`EndfieldSteamBridge`）、`src/Neverness`（`NTESteamBridge`），`src/Bridge` 是统一入口与管理窗口（`SteamCnBridge`）。
- `BridgeHost.exe` 是嵌入管理器的共用前端；载入时分别落地为各自的 `EndfieldBridge.exe` / `NTEBridge.exe`，再作为最终 Steam 入口复制到各自的桥接目录。
- 运行时按 EXE 名称/路径或 SteamAppID 选择适配器；计划任务运行的是各自数据目录 `app\` 下的管理器副本，由 EXE 名区分，不需要额外参数。
- 测试保持两套上游原有断言，并新增聚合入口与统一打包校验；离线测试不写入真实的 Steam 清单或执行游戏启动，除非显式使用实机模式。

## 风险与限制

- **非官方、有封号/失效风险**：修改 Steam 安装记录、计划任务提权、加载叠加层 DLL 都不是 Valve 或游戏厂商支持的行为；不同游戏的反作弊策略可能拒绝或事后处理。不要把它当作零风险方案。
- **不要同时让 Steam 下载国际服**：桥接伪装的是已安装状态。Steam 校验/更新可能把国际服文件写进桥接目录；请用“同步游戏更新”和标签页提示，先退出游戏与启动器再操作。工具只备份小型清单，不备份游戏文件。
- **升级/切换区服前先撤回**：例如终末地官服/B服切换、异环两个 Steam 条目切换；退出游戏和启动器后再撤回→重新载入。Steam 大版本更新或游戏启动链改动也可能需要等待适配器更新。
- **第一次载入或修复可能要求管理员**：管理器和辅助任务都是 `requireAdministrator/HighestAvailable`；请从可信来源获取发行包，并可自行用源码构建核对。
- **上游已知问题**：终末地适配器仍保留上游的 MaaEnd 共存问题（issue #13：占位 `Endfield.exe` 可能干扰 MaaEnd 识别 UID）。本项目未合入 Wudi-DP 的第三方共存补丁；若你在同一台 Windows 上用 MaaEnd，请先看上游 issue 再决定是否试用。
- **异环适配器很新**：来自 2026-12-22 的 v0.1.0，上游几乎无实机反馈；本仓库的实测结论见下方状态。

## 当前验证状态

### 2026-12-31 终末地改为“只开启动器”

- **现象**：12-31 23:01 从 Steam 启动终末地时，旧版适配器仍自动点击“开始游戏”，23:02 认为游戏窗口稳定后按旧逻辑提前关闭了启动器；随后游戏提示“请用官方启动器启动游戏”并退出（桥接状态已是 `finished`，且留下一个 `鹰角启动器` `Games.exe` 窗口）。启动器目录同期出现 `1.7.4` 更新痕迹。
- **修复**：本仓库的 `src/Endfield/BridgeRuntime.cs` 移除 `AssistStart` 自动点击线程、不再向鹰角启动器注入 `QTWEBENGINE_REMOTE_DEBUGGING`/CDP；`WatchBridge` 不再在游戏窗口稳定后关闭本轮启动器，而是让启动器保留到游戏退出（或 Steam 停止本轮）后清理；同时保留游戏优先级修正与重复叠加层 UI 清理。
- **上游**：截至 2026-12-31 23:05 核查，终末地上游最新代码只增加了明日方舟 B 服独立启动器识别，未包含此问题的修复；异环上游无更新。本修复是本仓库本地改动。
- **验证**：离线构建与测试全通过（终末地 211、异环 88、启动按钮脚本 34、打包校验），新构建已通过 `--restore`→`--enable` 回装并确认落地文件 SHA-256 与 `dist` 一致、两款常驻共存。**真机从 Steam 启动的最终验证由用户自测。**

### 2026-12-24 实机验证（通过）

环境：Windows 11 x64，Steam 安装在 `E:\steam`，账号 `FirePhoenix` 已切换至香港区并免费入库两个条目；两款国服客户端与官方启动器已事先安装并保持可登录状态。

| 项目 | 异环（Neverness to Everness） | 终末地（Arknights: Endfield） |
|---|---|---|
| Steam AppID | 4706890 | 4732690 |
| `--diagnose` | `Owned=true`，识别到 `NTELauncher.exe` 与 `HTGame.exe` | `Owned=true`，识别到 `Launcher.exe` 与 `Endfield.exe` |
| 启用 | `--profile neverness --enable` → `success:true`；生成 `appmanifest_4706890.acf`、`NTE Steam CN Bridge` 目录与两项任务 | 修复误判后 `--profile endfield --enable` → `success:true`；生成 `appmanifest_4732690.acf`、`Endfield Steam CN Bridge` 目录与两项任务 |
| 从 Steam 启动 | Steam 日志 `Game process added : AppID 4706890 … NTETW\NTETWLauncher.exe`；正式启动器为 `NTELauncher.exe` → `NTEGame.exe`，点击开始后出现 `HTGame.exe` | Steam 日志 `Game process added : AppID 4732690 … Endfield Steam CN Bridge\Endfield.exe`；桥接自动拉起鹰角启动器并点击开始，出现 `Games.exe` 与真正的 `Endfield.exe` |
| 游戏内验证 | 点击保存账号的“登录”后进入大世界（UID、角色 HUD、商铺管理界面均正常） | 着色器编译完成后标题画面可继续，进入可操作的基地探索界面（HUD、地图、任务、延迟 23 ms 正常） |
| 叠加层 | Steam 为真实游戏进程 44920 启动 `gameoverlayui64.exe`（PID 34728） | Steam 为真实游戏进程 46792 启动 `gameoverlayui64.exe`（PID 12916） |
| Steam 计时 | 正常退出后桥接 `status.state=finished`；退出时写入 `Playtime2wks=5`，撤回并重启 Steam 后 `Playtime=5`（分钟） | 正常退出后桥接 `status.state=finished`；Steam `localconfig.vdf` 写入 `Playtime=6`、`Playtime2wks=6`（分钟） |
| 撤回 | `--restore` → `success:true`，manifest、桥接目录和计划任务均已清理，计时记录保留 | 同左 |

实机测试同时发现并修复了一个误判：终末地适配器原先按通用进程名 `Endfield/Games/Launcher` 判断游戏是否在运行，而测试机常驻的 Wallpaper Engine 也有 `launcher.exe`，导致启用时报“请先退出游戏，并在托盘退出鹰角启动器”。修复改为仅把位于鹰角启动器目录/游戏目录内的进程视为本游戏相关进程，并加入 4 项路径过滤回归断言（相关进程识别 + Wallpaper Engine 忽略 + 同前缀目录忽略）。修复后构建、测试与启用均通过。

启动注意：在本机 Steam 库首次用 `steam://rungameid/4732690` 时，Steam 自身停在 `ShowEula` 等待用户响应且未显示可操作对话框；改从 Steam 库游戏页点击绿色“开始游戏”按钮后正常进入 `CreatingProcess` 并启动成功。遇到首次启动协议提示时按 Steam 界面正常确认即可。

尚未做视觉取证的项：`Shift+Tab` 叠加层画面截图、F12 截图与好友状态展示。Steam 日志与进程已确认叠加层组件为两款游戏的真实进程启动；异环测试过程中现场用户反馈看到过叠加层出现。

已知限制：测试机同时运行 Wallpaper Engine（Steam AppID 431960）时，`HKCU\Software\Valve\Steam\RunningAppID` 为 431960，终末地自动更新 watch 的 `Busy()` 会把它当作其它 Steam 游戏而暂缓自动同步；手动“同步游戏更新”不依赖该判断，但尚未在本机实机验证同步流程。

### 离线与构建状态

- 2026-12-24：统一构建通过；打包校验通过；终末地 **211** 项（含新增 4 项进程路径过滤回归）、异环 **88** 项、启动按钮 **34** 项测试全部通过。

## 许可与致谢

本项目代码采用 MIT 协议，见 [LICENSE](LICENSE)；上游版权与许可见 [NOTICE.md](NOTICE.md) 与 `licenses/`。游戏名称、商标与宣传图不属于代码许可；界面背景图来自两个上游仓库并由各自保留原归属。
