# Steam CN Bridge

把已有的《明日方舟：终末地》和《异环》**国服客户端**接入 Steam 游戏库的统一 Windows 工具：从 Steam 点“开始游戏”，仍运行国服客户端，同时获得 Steam 游玩时长、好友状态、Shift+Tab 叠加层和 F12 截图。

本仓库把两个上游适配器合进同一个管理程序：

- [SoledadAki/endfield-steam-bridge](https://github.com/SoledadAki/endfield-steam-bridge) **v0.3.4**（终末地官服/B服，静默启动与自动关闭启动器）
- [Joefixture/nte-steam-bridge](https://github.com/Joefixture/nte-steam-bridge) **v0.1.0**（异环国服，保留 `NTEGame.exe` 启动器与 OneSDK 管道）

两套适配器均为 MIT 协议，原许可证保留在 [licenses/](licenses) 并嵌入发行 EXE。

> **不是官方功能，也不切换服务器。** 桥接只改变 Steam 的本地启动与计时入口；账号、角色进度、充值和资源更新仍走国服。使用前请阅读下面的“风险与限制”。星穹铁道和原神目前不在 Steam，未包含在本工具中。

## 支持情况

| 游戏 | 适配器 | Steam 条目 | 国服启动方式 |
|---|---|---|---|
| 明日方舟：终末地 | Endfield（上游 v0.3.4） | 4732690 | 鹰角启动器自动点开始，游戏窗口稳定后关闭启动器 |
| 异环 | Neverness（上游 v0.1.0 移植） | 4706890（港台/亚区）、4508340（国际） | 显示并保留异环启动器，由它点击开始；游戏退出后收尾 |

两套状态彼此隔离：`%LOCALAPPDATA%\SteamCnBridge\endfield` 与 `%LOCALAPPDATA%\SteamCnBridge\neverness`，各有自己的 Steam 清单、备份、运行时配置和计划任务。**可以同时载入两款游戏**，在 Steam 库里各点各的开始按钮。

## 原理（为什么用官方条目会出现 Steam 时长与叠加层）

1. 备份对应游戏的 `steamapps/appmanifest_<AppID>.acf`，在独立目录 `steamapps/common/<BridgeFolder>` 放桥接入口 EXE（终末地为 `Endfield Steam CN Bridge`，异环为 `NTE Steam CN Bridge`），再写入 Steam 缓存的官方 BuildID 与 Depot 清单。
2. 从 Steam 启动时，Steam 以官方 AppID 运行桥接入口，并下发 `SteamAppId` / `SteamGameId` 等环境变量。
3. 桥接入口是普通权限；它通过每个游戏各自的 `HighestAvailable` 计划任务拉起提权辅助进程，加载 Steam 自带的 `GameOverlayRenderer64.dll`，再启动真正的国服启动器。
4. 桥接跟踪真正游戏进程：游戏在运行，Steam 就认为该官方 AppID 在运行，从而计时、显示好友状态、允许叠加层与截图。游戏退出后结束本轮会话并清理启动器。
5. “撤回载入国服”会恢复原安装记录并删除自己的计划任务；下载国际服或 Steam 更新时可用“同步游戏更新”重建正确清单。

不同游戏的启动链差异被保留：终末地由 CDP 点击“开始游戏”并在窗口稳定后关闭鹰角启动器；异环依赖 `NTEGame.exe` 的命名管道维持 OneSDK 自动登录，所以**必须保留异环启动器**并让它保持可交互。异环的启动 EXE 还可能位于 Steam 元数据的嵌套子目录（如 `NTETW\NTETWLauncher.exe`），安装服务按元数据的相对路径创建与校验。

## Steam 区服前提（重要）

本工具只伪造 Steam 的本地“已安装”状态用于启动已有国服客户端，**不会授予游戏许可，也不能绕过 Steam 区服限制**。载入按钮只有在当前 Steam 账号拥有对应条目时才可用。

2026-12-24 对 Steam 商店 `appdetails` 接口的实测：

| AppID | 商店标题 | 中国区 `cc=cn` | 香港区 `cc=hk` | 美国区 `cc=us` |
|---|---|---|---|---|
| 4732690 | Arknights: Endfield / 明日方舟：终末地 | 不可见 | 免费可入库 | 免费可入库 |
| 4706890 | Neverness to Everness / 異環（港台/亚区） | 不可见 | 免费可入库 | 不可见 |
| 4508340 | NTE: Neverness to Everness（国际服条目） | 不可见 | 不可见 | 免费可入库 |

也就是说：**国区钱包的 Steam 账号无法把这两款加入库**；香港区账号可同时入库终末地与 4706890，美国区账号可同时入库终末地与 4508340。请按 Steam 的真实区服规则使用有资格的账号，不要用代理伪装地区。只入库、不用下载国际服。若商店搜索有结果但页面不可用，以 `appdetails` 的 `success` 与客户端实际入库结果为准。

可用下面的只读诊断确认当前账号：`Account.Known` 应为 true、`Account.Owned`（异环看 `OwnedAppIds` 非空）应为 true。本项目实测机器上的账号 `FirePhoenix` 目前在两个条目上均为 `Owned=False`，且 Steam 内嵌商店页无法连接；实机启动尚未执行。

## 使用

> 需要 Windows 10/11 x64 与 .NET Framework 4.8（系统自带）。当前是开发版，优先从源码构建；Release 打包可用 `package.ps1`。

1. 登录 Steam，把《明日方舟：终末地》和《异环》（能看到的区服条目）**免费加入库**，不需要下载国际服。
2. 安装并登录对应的国服客户端；首次从一个干净的启动器状态开始（退出游戏与启动器）。
3. 以管理员身份运行 `SteamCnBridge.exe`（或从 Release 解压后运行）。
4. 在“终末地”或“异环”标签确认检测到的 Steam 账号、启动器与客户端路径，点击 **一键载入国服**。工具会正常退出并重启 Steam。
5. Steam 重启后从游戏库点击对应游戏开始：
   - 终末地：自动点击鹰角启动器里的“开始游戏”；若启动器在更新，工具不会点更新，可在启动器中完成后手动点开始。
   - 异环：会显示异环启动器，点击开始；游戏期间请勿手动退出启动器。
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

- 2026-12-24：统一构建通过；打包校验通过；终末地 207 项、异环 88 项、启动按钮 34 项测试全部通过。
- 统一 EXE 的只读探测已在本机识别 Steam 账号 `FirePhoenix`、终末地/异环国服客户端与匹配的启动器；当前账号尚未拥有两个免费 Steam 条目（`Owned=False`）。Steam 内嵌商店页打开终末地时显示“无法连接到服务器”；商店 API 显示国区不可见，因此**实机载入、Steam 计时、叠加层与截图测试尚未执行**，需要先在可入库的区服账号上完成入库。

## 许可与致谢

本项目代码采用 MIT 协议，见 [LICENSE](LICENSE)；上游版权与许可见 [NOTICE.md](NOTICE.md) 与 `licenses/`。游戏名称、商标与宣传图不属于代码许可；界面背景图来自两个上游仓库并由各自保留原归属。
