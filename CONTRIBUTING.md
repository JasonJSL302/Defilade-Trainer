# Contributing

Thanks for your interest in helping improve Defilade Trainer!

## Before you start
- Search existing issues and pull requests first.
- For bugs, use the [Bug Report form](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=bug_report.yml).
- For ideas, use the [Feature Request form](https://github.com/JasonJSL302/Defilade-Trainer/issues/new?template=feature_request.yml).
- Keep changes focused and explain the problem they solve.

## Scope and safety
- Do not commit game files, Steam runtime files, proprietary assets, saves, personal logs, or third-party code/binaries without documented redistribution permission.
- Do not add multiplayer-cheat features, anti-cheat bypasses, or online-advantage functionality.
- Keep all trainer behavior limited to offline/single-player use.
- Never overwrite the Steam original; document any compatibility or data-impacting behavior.

## AI-assisted contributions
AI tools may be used as development aids, but contributors remain responsible for the code they submit. If AI materially helped generate or modify a contribution, briefly disclose that assistance in the pull request description. Review generated code, verify its license and provenance, and run appropriate tests; do not submit unreviewed AI output or claim tests that were not performed.

## Local checks
Run `python3 -m tools.repository_guard` after staging files, then `python3 -m unittest discover -s tests -v`. For Godot policy changes, run `godot --headless --path prototype --script res://test_policy.gd`. See [TESTING.md](docs/TESTING.md). Mock tests are not game runtime verification.

## Pull requests
- Open a pull request against the `main` branch.
- Use the pull request template to summarize the change, related issue, and testing.
- Add tests and compatibility notes where applicable.
- Do not claim a game build is supported until in-game testing has been documented.

## Pull request checklist
- [ ] No unauthorized game content or third-party binaries included.
- [ ] Tests or manual verification documented.
- [ ] Compatibility impact recorded.
- [ ] Documentation and third-party notices updated.
- [ ] Steam original remains untouched.

Be respectful and constructive. Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).
