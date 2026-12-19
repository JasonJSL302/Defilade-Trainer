# Testing and compatibility reports

## Automated tests, no game needed

Requirements: Python 3.9+ (standard library only), Git, and optionally Godot 4.x.

Run from the repository root:

```sh
python3 -m tools.repository_guard
python3 -m unittest discover -s tests -v
godot --headless --path prototype --script res://test_policy.gd
```

The repository guard examines tracked paths and blob sizes. It is not a secret scanner or a license audit. Python tests build tiny synthetic app layouts in temporary directories; Godot tests exercise a synthetic policy without game code. Neither test installs a mod. CI runs the Python suite on Ubuntu and macOS, and the Godot policy suite on Ubuntu. GitHub-hosted test jobs do not have access to Steam, the retail game, or the maintainer's Mac.

## Read-only diagnostics

```sh
python3 -m tools.doctor
# For a non-default Steam library:
python3 -m tools.doctor --app "/path/to/Defilade.app"
# Optional: hash the executable and large resource pack (may take minutes).
python3 -m tools.doctor --fingerprint
```

The report intentionally omits personal file paths and arbitrary plist data. It does not prove file authenticity, build-stamp identity, supported APIs, or functional compatibility. Exit 0 means an observed version and required files are present; exit 2 means unknown version or invalid installation. Review even a sanitized report before sharing. The command does not start Steam, contact a service, or modify game files.

## In-game acceptance test (private experimental build only)

A maintainer with a legally obtained copy and a permitted integration should record:
1. Game version, exact build stamp, OS, CPU architecture, Trainer version; confirm original game starts.
2. Verify a backup exists outside the Steam installation. Verify a separate local application launches.
3. Start a normal offline single-player encounter, not tutorial, spectator, online lobby, or multiplayer. Keep automation disabled by default.
4. Open Trainer using the panel button and F8 / Fn+F8; verify toggling and game controls.
5. Record supply before and after a single manual change, and manpower before and after refill; compare to the game HUD, not just a panel message. If no change, record failure.
6. Record population cap before, after, and after restore; document whether the cap affects AI/all teams. Keep test caps conservative. Confirm restoration at match exit.
7. Verify repeated failure stops automatic changes; check no changes during pause, no active match, and spectator mode. Verify multiplayer guard safely on mock/offline test inputs first; do not enable cheats in an online match.
8. Verify closing the trainer and uninstalling/rolling back leaves the Steam copy unchanged and preserves saves. Test with Steam Cloud in mind; do not publish backups or saves.
9. Test update handling using synthetic or locally owned different-version data. Unknown versions must be rejected, not silently accepted.

Record each item as PASS, FAIL, or NOT TESTED, with a short note. Do not share private paths, raw logs, credentials, or game files. A preflight PASS is not a runtime PASS. Submit only results you actually observed.
