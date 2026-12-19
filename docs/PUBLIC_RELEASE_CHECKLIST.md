# Public release checklist

## Ownership and licensing
- [ ] Confirm authorship of every source file.
- [ ] Audit code copied/adapted from EA.3.8 and community mods.
- [ ] Record upstream URL, version/commit, author, license, and modifications.
- [ ] Obtain permission for components without clear redistribution rights, or exclude them.
- [ ] Confirm no game files, Steam libraries, proprietary assets, or private data are included.
- [ ] Add final `LICENSE` after the audit.
- [ ] Add `THIRD_PARTY_NOTICES.md`.

## Technical quality
- [ ] Clean install test on supported macOS.
- [ ] Apple Silicon tests on explicitly supported game builds.
- [ ] Verify actual in-match supply/manpower/population changes.
- [ ] Verify multiplayer modes disable trainer actions.
- [ ] Verify backup, rollback, update, and uninstall.
- [ ] Unknown game builds fail safely.
- [ ] Sign/notarize macOS app where feasible; publish checksums.
- [ ] Remove personal paths, usernames, save backups, and local logs from release artifacts.

## GitHub
- [ ] Create public repository `Defilade-Trainer`.
- [ ] Add README, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, issue/PR templates.
- [ ] Enable branch protection and pull-request review.
- [ ] Enable private vulnerability reporting.
- [ ] Add release notes, checksums, and compatibility matrix.

## Community
- [ ] State that the project is unofficial and single-player only.
- [ ] Publish install/update/rollback/uninstall instructions.
- [ ] Provide log-redaction guidance.
- [ ] Recruit testers before v1.0.
