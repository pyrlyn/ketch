# T25. Functional regression review

The fixes are on [`codex/t25-repo-bug-sweep`](https://github.com/pyrlyn/ketch/tree/codex/t25-repo-bug-sweep) in commits `c9bd6ad` through `3162dda`.

| ID | Severity | Change | Commit |
| --- | --- | --- | --- |
| BUG-001 | High | Drain stderr during the desktop handshake so verbose startup cannot block the greeting. | [c9bd6ad](https://github.com/pyrlyn/ketch/commit/c9bd6ad8327573b248fb22197b66788750c30307) |
| BUG-002 | Medium | Use the core’s Unicode whitespace rules for CLI and desktop search. | [655b459](https://github.com/pyrlyn/ketch/commit/655b45978a9b984b19ec5fe45c47e885bbb05562) |
| BUG-003 | Medium | Exercise the store’s package links against the real CLI and reject install links. | [15a4852](https://github.com/pyrlyn/ketch/commit/15a4852bc91d3109f5d9ff744b90183970585347) |
| BUG-004 | Medium | Refresh the two macOS Material Doctor images showing 0.0.2 instead of 0.0.4. | [a1ddd36](https://github.com/pyrlyn/ketch/commit/a1ddd36d0b8d9d6a3841212ea4b331c5cad3b2a1) |
| BUG-005 | Medium | Reject prefix-only version matches in both the pipeline and release workflow. | [903f246](https://github.com/pyrlyn/ketch/commit/903f246832ddc8dc685812dd1c719c175ff1bcfa) |
| BUG-006 | Medium | Run native and wire tests alongside desktop tests through mise. | [20c401e](https://github.com/pyrlyn/ketch/commit/20c401e23d8ebd5e6ec7b500ce9c7172fe633161) |
| BUG-007 | Medium | Wait for startup checks before capturing the Discover badge. | [801741a](https://github.com/pyrlyn/ketch/commit/801741a812601e9093a1411971c09dd4d2e1a2e4) |
| BUG-008 | Low | Document that only pushes to main trigger the push workflow. | [3162dda](https://github.com/pyrlyn/ketch/commit/3162ddaed549a5f38c5525dad7ba04a86471bda2) |

## Checks

On macOS arm64 with Temurin 21, Gradle 9.8.2, Conan 2.34.0 and the shared builds at the CI revision `cc286918`, ran the same command before and after the changes.

```sh
./gradlew build test macosArm64Test ktlintCheck detekt :desktop:e2e --continue --console=plain
```

The baseline at `a52cfb5` had 1,413 tests and two failures, both Material Doctor screenshots. The final run passed with 1,416 tests and all 36 screenshot comparisons. Gradle reused up-to-date tasks. Linux and Windows tests were not run locally.

Additional checks included `scripts/ci/smoke-test.sh`, `scripts/ci/smoke.sh macosArm64`, `scripts/ci/test-tasks.sh`, `scripts/ci/check-pipeline-docs.sh`, shell syntax, workflow YAML parsing, local documentation links and `git diff --check`.

The desktop handshake test filled stderr with 1 MiB before the greeting. Before the fix the test watchdog broke the deadlock. The native CLI accepted U+0085 as a nonempty query before the search fix. A real core rejected the fake's install URL. The smoke test accepted 1.2.30 for 1.2.3, and the original mise test graph selected only desktop tests. The documentation check caught the missing push filter.

After the Doctor references matched, one run captured Discover before the Doctor badge appeared. Waiting for both data sets fixed the 224-pixel difference. Two complete screenshot runs passed with the original threshold.

The project already had the stderr tail, Rust-compatible trimming, process fixtures and screenshot harness. The shared process helpers in pyrlyn-kit target native code. No new dependencies were needed.

## Open decision

The experimental Glass toolbar in T23 parses `KETCH_TOOLBAR` with `toLong()` in `Main.kt`. A nonnumeric value throws. Decide whether invalid input should leave the system title bar in place or signal an explicit configuration error.
