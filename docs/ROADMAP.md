# Development roadmap

## Stage A — Community foundation
- Public MIT repository, community guidelines and security policy.
- Read-only diagnostic CLI, protected artifact patterns, repository tests, and automatic checks.
- Independent, synthetic-only Godot policy prototype.

## Stage B — Game integration (blocked on permission/provenance)
- Document authorized game extension mechanism and obtain applicable upstream permission or implement a permitted independent replacement.
- Validate exact game build and interfaces. Build a narrowly scoped adapter with offline/session/seat guards and actual value readback.
- Implement reversible install/update/uninstall, save-safe operation, a distinct launcher icon, and an accessible Trainer UI.

## Stage C — Private acceptance testing
- Reproduce the prior resource-button failure on Apple Silicon and validate the fix.
- Test manual supply, refill, bounded automated refill and population-cap behavior, including scope and restoration.
- Exercise rollback and failure cases, and separate the prototype from the integration test environment.
- Recruit consenting testers with legally owned copies after permission review.

## Stage D — Public prerelease and maintenance
- Publish a reviewed source and permitted artifacts, checksums, documented compatibility, known limitations.
- Review changes to supported builds, reject unknown versions safely, and track issues.
- Stabilize only after evidence from multiple real-world tests.
