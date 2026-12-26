# ketch PR + release progress

Local-only note (gitexcluded). Times are Europe/Kiev (EET, UTC+2). Last updated: 2026-11-21 15:03 EET.

## Status: COMPLETE

All intended ready PRs are merged. Draft #9 (T22) was finished, CI-green, and merged. Draft #10 (T23) was left open with reasons. One new release, v0.0.3, was cut via the standard process, published, and verified. No rtok asset rename, no ketch-registry change. No earlier post-0.0.2 release existed.

## Merged this session

- #12 fix: recognize Kotlin/Native asset names like macosArm64 — merge 299e779, 2026-11-21 13:24:05 EET (11:24:05Z)
- #8 ci: GitHub Actions CI and release workflow (macOS arm64, Linux x64) — merge 7266d49, 13:24:26 EET (already merged when reached)
- #11 chore(deps): update dependency gradle to v9.9.1 — merge 4cc334f, 13:41:31 EET
- #5 docs: link the Windows 11 Figma design in AGENTS.md — merge d1ba3c9, 13:48:30 EET
- #7 release: 0.0.2 (sync Version.kt) — merge bbe5585, 13:49:43 EET
- #4 docs: code docs and README split — merge 272b23d, 13:55:51 EET
- #6 docs: link the Ketch Linux Figma design in AGENTS.md — merge f205744, 13:59:09 EET
- #9 T22: end-to-end desktop tests with screenshot comparison — MERGED (was draft). squash 99daace, 14:32:05 EET (12:32:05Z). CI 44902998876 green (linuxX64 + macosArm64). Local e2e 4/4 green.
- #13 release: 0.0.3 — squash c5a189d, 14:50:42 EET (12:50:42Z). CI 44904466978 green. Version bump only, from 99daace.

## Left unfinished

- #10 T23: recovered work-in-progress (T23-window-buttons) — still DRAFT, not merged.
  https://github.com/pyrlyn/ketch/pull/10
  ~10% recovered WIP: MacTitleBar.kt empty NSToolbar via JNA; tallTitleBar only if KETCH_TOOLBAR is set; probe() sleeps 4s and prints hit-tests. No TITLE_BAR inset in glass Shell.kt, no unified-vs-compact measurement, no docs, no visual QA of traffic lights / fullscreen. Shipping it would land a debug probe on main. Completing it is a real AppKit/JNA feature, not a tidy-up.

## Release

- Final: **v0.0.3** prerelease, published 2026-11-21 15:02:14 EET (13:02:14Z)
- URL: https://github.com/pyrlyn/ketch/releases/tag/v0.0.3
- Tag v0.0.3 -> c5a189d (release: 0.0.3 (#13) on main)
- Workflow: https://github.com/pyrlyn/ketch/actions/runs/44905917888 — success
  checks, build linuxX64, build macosArm64, release (draft created). Then the draft was published (creates the tag).
- Assets (checksums verified against SHA256SUMS and sidecars):
  - ketch-v0.0.3-aarch64-apple-darwin.tar.gz (2,759,980 bytes) sha256 86309ed4531c12f215287b2337600ae41aa79c39140b4fa4d55eaa8f06b256aa
  - ketch-v0.0.3-aarch64-apple-darwin.tar.gz.sha256
  - ketch-v0.0.3-x86_64-unknown-linux-gnu.tar.gz (6,084,454 bytes) sha256 6fd926d15aa696812021d2cbc7c0d204c8e3cfabf18454c82b06e05befebf765
  - ketch-v0.0.3-x86_64-unknown-linux-gnu.tar.gz.sha256
  - SHA256SUMS
- macOS binary extracted and run on this machine: Mach-O arm64, `ketch 0.0.3 · preview`
- Earlier release (kept): https://github.com/pyrlyn/ketch/releases/tag/v0.0.2 — no other releases were published between 0.0.2 and 0.0.3.

## Notes

- Stale local worktree ~/Grok/ketch-release-0.0.3 (branch release/v0.0.3 @ 1335b79) was not pushed or tagged. Fresh bump used ~/Grok/ketch-bump-0.0.3 (release/v0.0.3-main).
- Verify downloads live in ~/Grok/ketch-v0.0.3-verify (not /tmp).
- ketch-registry and rtok assets were not changed. `ketch upgrade rtok` will still fail until the registry include is updated (registry still pins rustc/cargo-dist patterns).
