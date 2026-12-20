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

## Installable release gates
- [ ] Confirm file-level provenance and permission for the game integration.
- [ ] For an all-MIT adapter, obtain MIT-compatible upstream permission or implement an independent authorized replacement. For the separate planned noncommercial package, review file-level scope and retain applicable upstream license, attribution and modification notices.
- [ ] Verify any required third-party loader's source, exact build, licenses, and redistribution rights; otherwise exclude it.
- [ ] Confirm the selected game extension mechanism is permitted by the game/platform rules.
- [ ] Implement/install only on an explicitly verified build; unknown builds fail safely.
- [ ] Verify clean installation and launcher on real Apple Silicon macOS (RC1 candidate prepared; no real Mac result yet).
- [ ] Verify real in-match supply and manpower changes; no false success.
- [ ] Verify real population cap changes, scope, and restoration.
- [ ] Confirm multiplayer actions, spectator mode and inactive matches are disabled.
- [ ] Verify save backup, rollback, update, uninstall and untouched Steam original.
- [ ] Confirm no game files, Steam runtime, proprietary assets, raw private logs, or saves in release.
- [ ] Document final dependency notices, signing status, checksums, and user instructions.
- [ ] Review final package; publish a prerelease only after all relevant blocking checks pass.
