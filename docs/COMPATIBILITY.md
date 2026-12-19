# Compatibility matrix

**No public game integration is currently supported.**

| Game build | macOS | Architecture | Local preflight | Real in-game behavior | Status |
|---|---|---|---|---|---|
| 0.1.247 | — | — | Original upstream target reported; not verified by this project | Not tested | Unsupported |
| 0.1.250 (18 Dec 18:47 build) | 26.5.1 | Apple Silicon | Beta 3 script and supply signatures: PASS; Beta 4 additionally found population-cap interface | Beta 4 mouse panel and auto supply at 10,000 confirmed by maintainer screenshot; F8/Ctrl+M failed; cap API reported 500 but stock army HUD disappeared; manpower initially unavailable. Beta 5 automatic manpower refill subsequently reported working; cap HUD and F8/Ctrl+M issues persist; real cap enforcement unverified | Experimental; not supported for public release |
| Any other build | — | — | Not reviewed | Not tested | Unsupported |

Private Beta 5 has 43 passing synthetic checks, including an experimental local production timer, and a maintainer subsequently confirmed automatic manpower refill. Its cap/HUD and F8/Ctrl+M issues persist; instantaneous training and alternate shortcut are unverified. Private Beta 6 has 52 passing synthetic checks, with focused keyboard and cap diagnostics; real-game retest pending. Launch duration observed for Beta 4: about one minute during verification and startup.

These are historical maintainer reports from 2026-12-19, not independently reproduced on a Mac in this repository. A game update may change its internal interfaces, build stamp, or resource formats even when the version string is unchanged. The read-only doctor identifies observed metadata only; it cannot authorize loading the trainer.

See [TESTING.md](TESTING.md) for the acceptance checklist and diagnostics. A supported entry requires evidence of actual resource readback, population-cap scope and restoration, offline-only actions, safe rollback, and a preserved Steam installation.
