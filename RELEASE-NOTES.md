# v0.1.0-beta.8 — macOS Apple Silicon experimental community preview

发布类型：GitHub prerelease（非稳定版，维护者选择先行公开实验性下载）
适用：Steam 正版 Defilade 0.1.256，Apple Silicon，离线单人。
免费非商业；独立 MIT 公共项目保持不变，派生安装包遵守随附许可。

## What is new
- Adapted from the private Beta 8 Fix (real maintainer overall success).
- Cmd+Shift+M and clickable Trainer panel; no F8/Ctrl+M.
- Supply and manpower tools, experimental unit cap and queue acceleration.
- Separate copy, strict game and dependency fingerprint checks, local diagnostic export.
- Automatic upstream dependency download after consent (or existing ZIP); source package excludes all native binaries and game files.

## Testing and limitations
58 synthetic checks passed. Existing private Fix tested by maintainer with a general positive report. New dependency extractor independently checked with the exact upstream archive, but public install path has not been rechecked on actual macOS. Population enforcement beyond stock cap, instant training per-feature timings, save/launcher and permitted game integration still need confirmation. Unofficial, offline-only, unnotarized local installer. Game developer permission for this integration is not confirmed; use only where permitted. No game assets or native loader redistributed. Do not claim stable or broad compatibility.

## Download / install
Download the ZIP asset, extract it and double-click 1-安装.command. Confirm download of the original 77 MB upstream dependency if prompted. If you already installed private Beta 8 Fix, no need to reinstall. Use 0-检查依赖.command for a no-game-install dependency check. Only the exact listed build is accepted.
