# Release process

## Source-only milestone
The public repository is currently a development project with read-only diagnostics and a synthetic independent policy. Do not label source snapshots as an installable game trainer. Never include private beta packages in releases.

## First installable prerelease
1. Complete all blocking items in [PUBLIC_RELEASE_CHECKLIST.md](PUBLIC_RELEASE_CHECKLIST.md), including provenance and real Mac match acceptance tests.
2. Use a narrowly scoped supported version and an authorized mod-loading mechanism. Support an ordinary single-player encounter only.
3. Build from a reviewed commit, not a local personal install. Review the exact release file list before packaging; exclude game files, native loaders without verified rights, saves, personal data, and proprietary icons.
4. Exercise clean install, update, rollback and uninstall with documented instructions. Do not disable Gatekeeper or SIP.
5. Publish release notes with tested builds, limitations, dependencies, checksums, and known issues. Sign/notarize an application where applicable and disclose signing status accurately.
6. Use a prerelease version such as `v0.1.0-beta.1` after review. Tag only the tested source commit. Do not publish a download link or stable version before these gates pass.
7. Verify downloads and hashes independently, and respond to breakage by updating the compatibility matrix.

For future game updates, keep older releases available with clear unsupported labels; verify both the game build and actual behavior before claiming support for a new version.
