# Compatibility matrix

**Experimental public preview available; no fully validated or officially authorized game integration claim.**

| Game build | macOS | Architecture | Local preflight | Real in-game behavior | Status |
|---|---|---|---|---|---|
| 0.1.247 | — | — | Original upstream target reported; not verified by this project | Not tested | Unsupported |
| 0.1.250 (18 Dec 18:47 build) | 26.5.1 | Apple Silicon | Beta 3 script and supply signatures: PASS; Beta 4 additionally found population-cap interface | Beta 4 mouse panel and auto supply at 10,000 confirmed by maintainer screenshot; F8/Ctrl+M failed; cap API reported 500 but stock army HUD disappeared; manpower initially unavailable. Beta 5 auto manpower reported working; Beta 6 Command+Shift+M and cap Restore confirmed by maintainer; cap readback 0 → 200 → 0; stock HUD may disappear during override; real cap enforcement unverified | Experimental; not supported for public release |
| 0.1.256 (reported 2026-12-20) | 26.5.1 | Apple Silicon | Beta 8 Fix private candidate: 58 synthetic checks; maintainer subsequently reported successful private use | General positive maintainer report; individual resource/cap/training measurements not supplied | Public experimental preview; no stable support |
| Any other build | — | — | Not reviewed | Not tested | Unsupported |

Private Beta 5 has 43 passing synthetic checks, including an experimental local production timer, and a maintainer subsequently confirmed automatic manpower refill. Private Beta 6 has 52 passing synthetic checks, with focused keyboard and cap diagnostics. Real-game retest confirmed Command+Shift+M and Restore (stock HUD returns). The original cap API returned 0, the override returned 200 and restoration returned 0; this does not establish the actual population limit or the scope of enforcement. The stock HUD remains a known limitation during overrides. Private Beta 7 removes F8 and Ctrl+M and retains the working shortcut and mouse access; 55 synthetic checks passed. Beta 7 real-game regression and instantaneous training remain unverified. Launch duration observed for Beta 4: about one minute during verification and startup.

These are historical maintainer reports from 2026-12-19 and 2026-12-20, not independently reproduced on a Mac in this repository. A game update may change its internal interfaces, build stamp, or resource formats even when the version string is unchanged. The read-only doctor identifies observed metadata only; it cannot authorize loading the trainer.

See [TESTING.md](TESTING.md) for the acceptance checklist and diagnostics. A supported entry requires evidence of actual resource readback, population-cap scope and restoration, offline-only actions, safe rollback, and a preserved Steam installation.

The maintainer reports Steam updated to 0.1.256 on 2026-12-20. EA.3.8 (0.1.247) installation stopped on its Info.plist checksum check; the private Beta 7 and RC1 are pinned to 0.1.250 and are not validated on the new build. Upstream EA.3.9 targets 0.1.249, not 0.1.256. The maintainer elected to publish an explicitly experimental preview while detailed acceptance and game integration authorization review remain outstanding.

A private Beta 8 candidate pins the maintainer-reported full 0.1.256 engine SHA-256, validates the locally obtained upstream loader and runs a real-build preflight before installing a separate copy. It has 58 passing synthetic checks; the subsequent private Beta 8 Fix with the known, locally supplied loader received a positive maintainer real-use report on 2026-12-20. The full preflight output, separate resource measurements, effective cap enforcement and individual training results were not supplied. [Public v0.1.0-beta.8 experimental preview](https://github.com/JasonJSL302/Defilade-Trainer/releases/tag/v0.1.0-beta.8) now contains source/scripts only; the upstream loader is obtained separately from its author's official release. No fully supported-version claim.
