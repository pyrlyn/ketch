---
title: CI and releases
aliases:
  - Releasing
tags:
  - ketch
  - guide
---

# CI and releases

Three GitHub Actions workflows live in [.github/workflows](../.github/workflows). Local builds and
the mise tasks they call are in [[building|Building]].

## The pipeline

[ci.yml](../.github/workflows/ci.yml) (workflow `pipeline`) runs on every push to `main`, on manual
dispatch, and once for a pull request: when it is opened or marked ready for review. Drafts and later
pushes start nothing. Comment `/ci` or `run ci` on the pull request to run it for the last commit
([ci-command.yml](../.github/workflows/ci-command.yml)); the job `manual result` copies the result of
such a run to the commit.

```mermaid
flowchart LR
    lint["ktlint and detekt"] --> linux["test linuxX64"] --> macos["test macosArm64"] --> gate["gate"]
    linux --> windows["test mingwX64"] --> gate
```

ktlint, detekt and the check of the generated workflows run first, then Linux x64. When it is green,
macOS arm64 and Windows x64 run in parallel. A failed job stops the rest. The last job, `gate` (check
name `pipeline / gate`), succeeds only when all of them did.

| Job | Runner | mise task | What it runs |
| --- | --- | --- | --- |
| `ktlint and detekt` | `ubuntu-latest` | `lint`, `install-test` | `ktlintCheck` and `detekt`, then [install.sh](../install.sh) against a stand-in release |
| `test linuxX64` | `ubuntu-latest` | `ci-linux` | `linuxX64Test` and the linuxX64 release link, with `-Pdiffuser.allTargets=true` |
| `test macosArm64` | `macos-15` | `ci-macos` | `macosArm64Test`, `ktlintCheck`, `detekt` and the macosArm64 release link |
| `test mingwX64` | `windows-latest` | `ci-windows` | `mingwX64Test` and the mingwX64 release link, with ktlint skipped |

Each test job:

1. Checks out this repository and `pyrlyn/packages` at a pinned commit into `packages/`, and points
   `SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`, `KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`,
   `KOTLIN_FLUENT_DIR` and `KOTLIN_ADWAITA_DIR` at it.
2. Runs the composite action [ci-tools](../.github/actions/ci-tools/action.yml): mise (the versions
   in `mise.toml`), the Gradle cache and a cache of `~/.konan`.
3. Warms the Kotlin/Native toolchain with `mise run konan-bootstrap`, which links a tiny program in
   [scripts/ci/konan-bootstrap](../scripts/ci/konan-bootstrap).
4. Runs the platform task from the table.
5. Runs `mise run smoke`, which checks that the release binary's `--version` reports `VERSION`
   ([smoke.sh](../scripts/ci/smoke.sh)).

On failure the test reports are uploaded as an artifact.

Details that differ per system:

- Every command runs through `mise run --shell 'bash -c'`. Windows needs the flag because mise's
  default shell there is `cmd /c`; the other systems use it so the steps stay identical.
- The Linux job installs `libunistring-dev` with apt, which the `ketch-core` test binary links.
- The Windows job turns `core.autocrlf` off, because snapshots and fixtures are compared byte for
  byte.
- ktlint is skipped on Windows because its excludes match `/` paths only, so it would lint
  generated SQLDelight code there. The lint and macOS jobs cover the same sources.

The desktop app's end-to-end screenshot tests (`:desktop:e2e`) are not part of this pipeline; they
run locally and in the Docker image and the Windows VM described in [[building|Building]].

## Releasing

The version has one source: `VERSION` in
[Version.kt](../ketch-core/src/commonMain/kotlin/ketch/core/Version.kt). Bump it through a pull
request, then start [release.yml](../.github/workflows/release.yml) by hand on `main`.

The workflow has a `dry-run` input, which defaults to true. A pull request that changes
`release.yml` also runs it as a dry run.

| Job | What it does |
| --- | --- |
| `checks` | Reads `VERSION`, derives the tag `v<VERSION>`, refuses a real release whose tag already exists or that is not run from `main`, and writes release notes from the commits since the previous version tag |
| `build` | Per target (macosArm64, linuxX64, mingwX64): tests, links the release binary, checks `--version`, and packs `ketch-v<VERSION>-<triple>.tar.gz` with the binary and `README.md`, plus a `.sha256` file |
| `release` | Only when `dry-run` is false: creates a draft prerelease on the exact `main` commit with every archive, every `.sha256` and `SHA256SUMS` |

The triples are `aarch64-apple-darwin`, `x86_64-unknown-linux-gnu` and `x86_64-pc-windows-gnu`.
The release stays a draft; publishing it by hand creates the tag.

The workflow releases the command line only. The desktop app's packages are built locally with
`mise run package-dmg`, `package-deb` or `package-msi`.

## Dependency updates

[renovate.json](../renovate.json) configures Renovate for this repository.
