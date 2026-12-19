# Third-party notices and provenance

The public repository contains original project source, tests and documentation. It does not distribute any Defilade files, upstream community mod source, native loader, external Godot executable, or game icon.

## Historical experimental dependencies (not distributed)
The maintainer's private EA.3.8-based experiment is not the public MIT implementation.

| Component | Source / version recorded | License evidence | Status |
|---|---|---|---|
| Defilade Community Mods | [VannilaCat](https://github.com/VannilaCat/Defilade-Community-Mods), supplied EA.3.8 macOS archive | Supplied `LICENSE.txt`: noncommercial use and redistribution conditions, attribution and modification notices; commercial use requires written authorization | Adapted implementation withheld; exact file provenance and permission review pending |
| Community Sentry Godot native loader | EA.3.8 supplied macOS binary; Sentry Godot 2.4.0 community build | Supplied native notices list MIT Sentry, MIT godot-cpp (507ed9d), MIT Zig (0.14.1), LLVM licensing and other notices | Modified loader's source/commit and full redistribution chain not verified; excluded |
| Game / Steam | RBGames / Valve, locally owned game installation | Not covered by project MIT license | Excluded |
| Community translation and assets | EA.3.8 mod pack | Mixed licenses and incomplete provenance | Excluded; not project scope |

The original upstream author is VannilaCat (香草的萌物主). No claim of endorsement or of permission to relicense their work is made. No separate game asset, native loader, or adapted community script may be committed without documented review. See [LICENSING.md](docs/LICENSING.md).

## External development tools
CI invokes [actions/checkout v4.2.2](https://github.com/actions/checkout) (MIT), pinned by commit, and downloads an official [Godot 4.8](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) release for standalone tests after verifying its SHA-256. The Godot engine is MIT-licensed with third-party notices; see [Godot license](https://godotengine.org/license/). These tools are not bundled in project releases. Python and Git are provided by the development/CI environments.
