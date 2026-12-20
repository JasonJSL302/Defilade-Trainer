# Public release checklist

Checked boxes refer to completed work, not promises. The public source-only development project and a functioning game integration are separate milestones.

## Community foundation
- [x] Create the public repository and original-code MIT license.
- [x] Add README, contribution guidelines, conduct/security policy, issue/PR templates.
- [x] State unofficial, offline-only scope and expected compatibility limitations.
- [x] Provide read-only diagnostics, artifact guard, tests and CI configuration.
- [x] Provide compatibility/test guidance and release instructions.
- [x] Verify remote CI runs successfully on both runners ([first successful run](https://github.com/JasonJSL302/Defilade-Trainer/actions/runs/50479386368)).
- [ ] Enable appropriate main-branch protections (at minimum prevent deletion and force-push; avoid locking out sole maintainer).
- [ ] Enable and verify private vulnerability reporting.

## Installable release and acceptance gates

The maintainer elected to make [v0.1.0-beta.8](https://github.com/JasonJSL302/Defilade-Trainer/releases/tag/v0.1.0-beta.8) available as an experimental preview before all gates are complete. The unchecked items are still outstanding; the release is not a stable version, an official authorization, or full compatibility certification.
- [ ] Confirm file-level provenance and permission for the game integration.
- [ ] For an all-MIT adapter, obtain MIT-compatible upstream permission or implement an independent authorized replacement. For the separate planned noncommercial package, review file-level scope and retain applicable upstream license, attribution and modification notices.
- [ ] Verify any required third-party loader's source, exact build, licenses, and redistribution rights; otherwise exclude it.
- [ ] Confirm the selected game extension mechanism is permitted by the game/platform rules.
- [ ] Implement/install only on an explicitly verified build; unknown builds fail safely.
- [ ] Verify clean installation and launcher of the public package on real Apple Silicon macOS (private Beta 8 Fix received a general positive report).
- [ ] Verify real in-match supply and manpower changes; no false success.
- [ ] Verify real population cap changes, scope, and restoration.
- [ ] Confirm multiplayer actions, spectator mode and inactive matches are disabled.
- [ ] Verify save backup, rollback, update, uninstall and untouched Steam original.
- [x] Confirm public preview archive contains only text/source, not game binaries, native loaders, proprietary assets, raw private logs, or saves.
- [x] Document dependency notices, local signing status, checksums, and user instructions for the public preview.
- [ ] Complete full acceptance and permission review before declaring stable support; the maintainer explicitly authorized earlier experimental preview distribution.
