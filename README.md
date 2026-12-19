# Defilade Trainer

**Independent, community-maintained single-player helper for Defilade on macOS.**

> **Status: Planning / experimental.** This repository scaffold is documentation only. It is not an official Defilade product and does not claim compatibility with any game build until documented in-game tests pass.

Defilade Trainer aims to make optional single-player quality-of-life tools easier to install and maintain on macOS, initially focusing on Apple Silicon.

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
| Repository documentation scaffold | Prepared |
| Source provenance and license audit | Required before public code release |
| Installer / launcher | Experimental; requires independent review |
| Version detection | Planned |
| F8 trainer | Not independently verified for public release |
| In-game compatibility matrix | Not established |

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
See `docs/ARCHITECTURE.md`, `docs/COMPATIBILITY.md`, `docs/LICENSING.md`, and `docs/PUBLIC_RELEASE_CHECKLIST.md`.

## License
Defilade Trainer's original source code and documentation are released under the [MIT License](LICENSE). Third-party components and proprietary game materials are not covered by this license; see [docs/LICENSING.md](docs/LICENSING.md).

## AI-assisted development
AI tools have been used to assist the project maintainer with planning, drafting documentation, and development tasks. AI-generated suggestions or code are not treated as automatically correct: the maintainer is responsible for reviewing contributions, checking licensing and provenance, and validating behavior through testing. AI tools are not project authors, maintainers, or contributors.

## Reporting issues and suggesting features
- [Report a bug](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=bug_report.yml)
- [Suggest a feature](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=feature_request.yml)
- Before opening a new issue, search existing issues to avoid duplicates.

When reporting a bug, include macOS version, Mac architecture, game build, Trainer version, reproduction steps, and sanitized logs. Remove usernames, local paths, tokens, and personal data. Never upload game archives, proprietary files, or private save data.

## Contributing
Contributions are welcome within the project's scope. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Pull requests use the repository's template to describe changes and testing.

## Disclaimer
Defilade Trainer is independent and is not affiliated with, endorsed by, or sponsored by RBGames, Valve, or third-party mod authors. Defilade and related marks belong to their respective owners. Intended for offline/single-player use only. Respect game terms, platform rules, and third-party licenses.
