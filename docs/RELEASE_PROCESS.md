# Release process

## Source-only milestone
The main branch remains an MIT development project with read-only diagnostics and a synthetic independent policy. Do not label source snapshots as an installable game trainer. Never include private beta packages in releases.

## General release acceptance process
1. Complete all blocking items in [PUBLIC_RELEASE_CHECKLIST.md](PUBLIC_RELEASE_CHECKLIST.md), including provenance and real Mac match acceptance tests.
2. Use a narrowly scoped supported version and an authorized mod-loading mechanism. Support an ordinary single-player encounter only.
3. Build from a reviewed commit, not a local personal install. Review the exact release file list before packaging; exclude game files, native loaders without verified rights, saves, personal data, and proprietary icons.
4. Exercise clean install, update, rollback and uninstall with documented instructions. Do not disable Gatekeeper or SIP.
5. Publish release notes with tested builds, limitations, dependencies, checksums, and known issues. Sign/notarize an application where applicable and disclose signing status accurately.
6. Use a prerelease version such as `v0.1.0-beta.1` after review. Tag only the tested source commit. Do not declare stable or supported operation before these gates pass. Any explicitly approved experimental preview with outstanding gates must identify them in release notes.
7. Verify downloads and hashes independently, and respond to breakage by updating the compatibility matrix.

For future game updates, keep older releases available with clear unsupported labels; verify both the game build and actual behavior before claiming support for a new version.

## Experimental community preview exception (2026-12-20)
At the maintainer's explicit direction, [v0.1.0-beta.8](https://github.com/JasonJSL302/Defilade-Trainer/releases/tag/v0.1.0-beta.8) is a separate, noncommercial experimental prerelease with incomplete game integration permission and runtime acceptance review, not a stable version. The release uses the dedicated `community-preview-beta8` branch, includes only source/text and notices, and acquires the loader separately from the original author's pinned GitHub archive. The one-time GitHub Actions workflow builds the ZIP from the release commit, checks files and fingerprints, generates SHA-256, and refuses to overwrite an existing release. The main branch retains its MIT license. Outstanding gates stay open, and users must use the integration only where permitted.
