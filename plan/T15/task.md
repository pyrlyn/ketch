---
status: in progress
priority: P2
complexity: 3
readiness: 50%
agent:
---

# T15. Release and docs

Release artefacts `ketch self upgrade` accepts, install scripts, CI on macOS and Linux, and the
user docs ported from `../ketch/docs`, with the Rust tests of the scripts and tooling:
`tests/install_sh.rs`, `tests/install_ps1.rs`, `tests/release_changelog.rs`, `tests/site_version.rs`.

Done: `install.sh` with its test (`scripts/ci/install-test.sh`), the manifest and registry references and the
manifest schema under `docs/`. Left:

- `install.ps1` with its test, on a machine that has PowerShell.
- A Linux arm64 binary in the release workflow. Until then the README does not list one and `install.sh` refuses it.
- The Rust tests `release_changelog.rs` and `site_version.rs`, or the decision that the release workflow and the
  shared site generator replace them.
