# Maintainer setup

GitHub settings are not part of the repository source and may require the owner's access.

- In Settings → Rules → Rulesets (or Branches), protect `main` against force pushes and deletion. When CI is working, consider requiring checks and pull requests. Do not require an independent approval while there is only one maintainer unless another reviewer is available.
- In Settings → Advanced Security, enable private vulnerability reporting. Verify that the Security → Advisories page offers a private report form.
- Review Actions settings; keep workflow tokens read-only by default and require safe approval of outside contributions where appropriate.
- Review the repository description and topics; do not imply official affiliation or active game support.
- Keep no public release marked stable until the [release gates](PUBLIC_RELEASE_CHECKLIST.md) are complete.

See [GitHub private reporting documentation](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/configure-vulnerability-reporting/configure-for-a-repository).
