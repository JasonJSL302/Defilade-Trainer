# Architecture (proposal)

Split the project into auditable components:

1. **Launcher** — locates the game and launches the selected community instance.
2. **Compatibility checker** — reads version metadata and verifies known API signatures; unknown builds fail closed.
3. **Installer/updater** — creates or updates a separate community copy, backs up user data where needed, verifies checksums, and supports rollback/uninstall.
4. **Trainer module** — single-player UI and game API calls only.
5. **Diagnostics** — structured logs with usernames and home-directory paths redacted.

Do not bundle game content, Steam redistributables, or third-party loaders until licenses and redistribution permissions are documented. Prefer user-supplied local files or official upstream links where permitted.

Principles: Steam original is read-only; no destructive operation without confirmation; every install/update has rollback; real single-player matches are required for functional verification.

## Current implementation boundaries

- `tools/doctor.py`: read-only metadata checks and optional hashes; never approves runtime use.
- `prototype/trainer_policy.gd`: independent proposal/readback policy tested with synthetic data. No game calls, integration hooks or native code.
- `tools/repository_guard.py`: tracked-file filename and size guard, not a provenance audit.
- Future integration, installer and launcher: withheld pending upstream permission review and real Mac testing.
