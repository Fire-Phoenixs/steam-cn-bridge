# Third-party notices / 上游归属

本项目组合了两个 MIT 上游项目的代码，并保留了原版权声明：

1. **Endfield Steam Bridge** — https://github.com/SoledadAki/endfield-steam-bridge (v0.3.4)
   - Copyright (c) 2026 Endfield Steam Bridge contributors
   - 源文件：src/Endfield/*（基本原样，改动：统一入口、隔离状态目录、自调用带 profile、产品名校验）；背景图 assets/endfield-background.png
   - 许可证全文：licenses/Endfield.MIT.txt（也嵌入 EXE：EndfieldSteamBridge.License）
2. **NTE Steam Bridge** — https://github.com/Joefixture/nte-steam-bridge (v0.1.0)
   - Copyright (c) 2026 NTE Steam Bridge contributors；其 LICENSE 注明基于 Endfield Steam Bridge
   - 源文件：src/Neverness/*（基本原样，改动：统一入口、隔离状态目录、自调用带 profile、产品名校验）；背景图 assets/nte-background.png
   - 许可证全文：licenses/NTE.MIT.txt（也嵌入 EXE：NTESteamBridge.License）

新增的统一入口、管理窗口、调度器、构建/测试/打包脚本与图标由 Steam CN Bridge contributors 以 MIT 许可发布。两套上游运行时保持独立命名空间，方便以后分别跟进上游修复；上游原许可声明继续适用于对应文件。

另致谢：Wudi-DP/endfield-steam-bridge（MaaEnd 共存思路，但本仓库未合入其补丁）；iRyougi/WutheringWavesSteamHelper（仅调研参考，未使用其代码）。
