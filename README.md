# Defilade Trainer

**Independent, community-maintained single-player helper for Defilade on macOS.**

> **Status: Experimental — first public prerelease candidate prepared.** Private Beta 8 Fix received positive maintainer feedback on Steam 0.1.256 (Apple Silicon Mac). The separate noncommercial `v0.1.0-beta.8` installer candidate has been assembled, without game files or bundled native libraries. It is not yet public; game integration permission and final acceptance are outstanding.

Defilade Trainer aims to make optional single-player quality-of-life tools easier to install and maintain on macOS, initially focusing on Apple Silicon.

## Downloads / 下载
- [Releases](https://github.com/JasonJSL302/Defilade-Trainer/releases) — planned location for the first installable prerelease. **No installer has been published yet.**
- [Download current MIT development source (ZIP)](https://github.com/JasonJSL302/Defilade-Trainer/archive/refs/heads/main.zip) — read-only diagnostics and synthetic prototype only; this is not the game installer.
- [Beta 8 progress and limitations](docs/COMPATIBILITY.md) · [Release checklist](docs/PUBLIC_RELEASE_CHECKLIST.md)

## Goals
- Reversible installer and uninstaller.
- Detect game build and fail safely on unknown versions.
- Keep the Steam installation untouched; use a separate community copy where permitted.
- Optional single-player supply, manpower, and population-cap controls, subject to verified APIs.
- Clear diagnostics and community contributions.

## Non-goals
- Multiplayer cheating, matchmaking manipulation, anti-cheat bypass, or online advantage.
- Redistribution of Defilade game files, Steam runtime files, proprietary assets, or third-party mods without explicit permission.

## Current status
| Area | Status |
|---|---|
| Public MIT source and documentation | Available |
| Read-only compatibility doctor | Implemented |
| Independent supply/refill/cap policy prototype | Synthetic tests only |
| Automatic repository checks | Configured |
| Game integration / installer / launcher | Private Beta 8 Fix usable per maintainer; separate binary-free release candidate prepared |
| Real in-game verification | General positive maintainer report; individual feature acceptance still outstanding |
| Public installable release | Not available |

## Try the public development tools

Requires Git and Python 3.9 or later; no extra Python packages are needed.

```sh
git clone https://github.com/JasonJSL302/Defilade-Trainer.git
cd Defilade-Trainer
python3 -m tools.doctor
python3 -m unittest discover -s tests -v
```

The doctor reads the installed app's metadata and checks its files. It does not launch the game, install a mod, or certify runtime compatibility. For a custom game library or optional file fingerprints, see [testing and diagnostics](docs/TESTING.md). To test the standalone Godot policy, see [prototype](prototype/README.md).

## Safety
1. Close Defilade and Steam before install/update.
2. Back up saves before operations that change game data.
3. Never overwrite the Steam original.
4. Keep sanitized logs for bug reports.
5. Do not upload game archives, proprietary files, or private save data.

## Requirements (planned)
- macOS; Apple Silicon first. Intel support is not promised.
- Legitimate Steam installation of Defilade.
- A game build listed as supported in release notes.
- Dependencies only where their licenses and redistribution permissions allow.

## Development
See [architecture](docs/ARCHITECTURE.md), [compatibility](docs/COMPATIBILITY.md), [testing](docs/TESTING.md), [roadmap](docs/ROADMAP.md), [licensing](docs/LICENSING.md), and [release checklist](docs/PUBLIC_RELEASE_CHECKLIST.md).

## License
Defilade Trainer's original source code and documentation are released under the [MIT License](LICENSE). Third-party components and proprietary game materials are not covered by this license; see [docs/LICENSING.md](docs/LICENSING.md).

## AI-assisted development
AI tools have been used to assist the project maintainer with planning, drafting documentation, and development tasks. AI-generated suggestions or code are not treated as automatically correct: the maintainer is responsible for reviewing contributions, checking licensing and provenance, and validating behavior through testing. AI tools are not project authors, maintainers, or contributors.

## Reporting issues and suggesting features
- [Report a bug](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=bug_report.yml)
- [Suggest a feature](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=feature_request.yml)
- Before opening a new issue, search existing issues to avoid duplicates.

When reporting a bug, include macOS version, Mac architecture, game build, Trainer version, reproduction steps, and sanitized logs. Remove usernames, local paths, tokens, and personal data. Never upload game archives, proprietary files, or private save data.

## 中文简介
Defilade Trainer 是独立、非官方的 macOS 单人修改器开发项目，原创代码使用 MIT 许可。目前公开的是只读版本检测工具和模拟测试原型，**不是可安装的游戏修改器**。已准备 v0.1.0-beta.8 免费非商业安装候选；私人版在 0.1.256 Apple 芯片 Mac 上已有总体正常反馈。仍需完成所选加载机制许可核实和公开包验收，之后才会在 Releases 放出安装包。欢迎提交 Issue 或贡献原创代码。

## Contributing
Contributions are welcome within the project's scope. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Pull requests use the repository's template to describe changes and testing.

## Disclaimer
Defilade Trainer is independent and is not affiliated with, endorsed by, or sponsored by RBGames, Valve, or third-party mod authors. Defilade and related marks belong to their respective owners. Intended for offline/single-player use only. Respect game terms, platform rules, and third-party licenses.
