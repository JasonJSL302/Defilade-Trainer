# Defilade Trainer — v0.1.0-beta.8
**Experimental community prerelease · Apple Silicon macOS · offline single-player only**

本包是免费非商业社区派生的公开预发布测试版，不是官方 Mod，也不是完全 MIT 许可的版本。仅在游戏及平台条款允许时使用。请勿用于联机。维护者选择在游戏开发方明确许可及完整公开包验收仍待确认时先提供实验性下载。没有获得官方授权的声明；仅在适用规则允许时使用。私有 Beta 8 Fix 已获维护者总体正常反馈，但此包的自动依赖流程尚未在真实 Mac 上重新验收。

## 安装（简体中文）
1. Steam 正版 Defilade，必须是 0.1.256 且主程序指纹匹配；不支持其他构建，不需要强行降级。Apple 芯片 Mac，测试者使用 macOS 26.5.1。
2. 手动备份重要存档，退出正在运行的游戏，保持 Steam 登录。独立副本需要约 6 GB，建议预留至少 8 GB 加备份空间。
3. 完整解压本 ZIP，双击 **1-安装.command**。如果 Downloads 已有精确的原作者 EA.3.8 Mac ZIP，自动使用；否则询问是否从原作者的 GitHub 下载（约 77 MB），或选择已有 ZIP。安装器核对 ZIP 与加载器 SHA-256，只在临时目录提取需要的原生加载器，不运行原作者整合包安装器。我们不托管该加载器，也不分发任何游戏文件或游戏素材。
4. 真实预检成功显示 PASS 和安装完成后，双击 2-启动.command，在离线单人遭遇战按 **Command+Shift+M** 或点击 Trainer。
5. 可选：launcher/5-创建启动器.command 创建独立本地签名的 Defilade Trainer Beta 8.app。每次启动前核对原版版本与资源，可能需约一分钟以上。不要关闭 macOS 安全防护。如果 macOS 拒绝启动，请停止并联系维护者。
6. 如果已经安装私人 Beta 8 Fix，安装器不会覆盖；该私有版可继续使用，无需重装。要仅测试新的依赖入口，先运行 0-检查依赖.command（不会复制或启动游戏）。

## English installation
Requires an owned Steam copy of Defilade 0.1.256 with the exact tested engine fingerprint on an Apple Silicon Mac. Back up saves, close the game and keep Steam signed in. Extract the ZIP, run 1-安装.command, and consent to downloading the exact upstream archive, or select an existing copy. The original archive and extracted loader are both SHA-256 verified. If preflight passes, run 2-启动.command and open the Trainer in an offline single-player match using Cmd+Shift+M or its on-screen button. Optional launcher: launcher/5-创建启动器.command. Running 0-检查依赖.command checks the upstream dependency without installing or launching the game.

## Features / known limitations
- Automatic supply floor and manual supply addition; automatic/manual manpower refill.
- Cmd+Shift+M and mouse button; retired F8 and Ctrl+M.
- Experimental population cap uses a shared per-team interface. The original HUD may hide during override; restore worked in the previous private version. Effective cap enforcement above the stock limit is not established.
- Experimental instant training accelerates already purchased local queues only. Real per-feature timing evidence is still outstanding.
- Private Beta 8 Fix received a general positive maintainer report on a real Apple Silicon Mac; 58 synthetic checks passed. Detailed real-build feature acceptance, public distribution installer regression, save isolation, and authorization of the extension mechanism are not complete. Do not treat this as a verified stable release.
- Independent copy and best-effort backup; possible shared saves. Source game is untouched. Local ad-hoc signature, not notarized.
- Unknown or changed original game builds are rejected; future patches may require new versions.
- No guarantee of compatibility with other mods. Never enable or attempt to test cheats in multiplayer.

## Uninstall / diagnostics
Close the game. Use 4-定位安装目录.command to locate only the independent SoloTrainer-0.1.256-beta8 directory, then move it to Trash manually. Remove the optional separate Beta 8.app if created. Keep the Steam game, old versions and backup/report directories. Use 3-导出诊断.command after clicking Save diagnostic, share only the summarized Trainer lines, never the entire game log or file paths.

## Attribution and license
Independent public MIT project: https://github.com/JasonJSL302/Defilade-Trainer
Community-derived noncommercial package: preserve LICENSE.txt, 署名.txt and 原生组件许可.txt. The adapted upstream community materials retain their applicable noncommercial terms (not MIT). Original community author VannilaCat: https://github.com/VannilaCat/Defilade-Community-Mods. Exact loader dependency is acquired directly from https://github.com/VannilaCat/Defilade-Community-Mods/releases/tag/v1.0.0-EA.3.8 and is NOT bundled. No RBGames, Valve, or upstream author endorsement is implied. Game files, trademarks and all other third-party materials remain their owners' property.
