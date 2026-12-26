<h1><picture><source media="(prefers-color-scheme: dark)" srcset="brand/logo-dark.svg"><img src="brand/logo.svg" width="32" height="32" alt="" align="absmiddle"></picture> ketch</h1>

Install any CLI tool or app straight from its GitHub releases — no formula, checked against the published checksum, versioned, and cleanly removable.

This is the Kotlin implementation of ketch. The earlier Rust tree lives in [pyrlyn-archive/ketch](https://github.com/pyrlyn-archive/ketch).

- **`ketch`** — the command line, built with Kotlin/Native for macOS (arm64), Linux (x86_64, arm64) and Windows (x64).
- **Ketch desktop** — one Compose Multiplatform app for macOS, Windows and Linux: Liquid Glass on macOS, a Windows 11 look on Windows, a dark Adwaita-style look on Linux. It runs the native `ketch` and talks to it over a JSON-lines protocol.

Status: early port. What is ported so far is tracked in [plan/README.md](plan/README.md).


## Quick start

Toolchain versions are pinned in [`mise.toml`](mise.toml). Install [mise](https://mise.jdx.dev/), then:

```bash
mise install                 # JDK 21, Gradle, Conan
mise run build               # compile, tests, ktlint, detekt
```

The build also needs the shared packages in the workspace's `packages/` ([details](docs/building.md)). After a successful build:

```bash
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop             # the Compose desktop app
```

The binary path above is the Kotlin/Native debug executable on macOS arm64. Linux and Windows paths and packaging are in [Building](docs/building.md).

## Example

```bash
ketch install owner/repo     # install from a GitHub repository's releases
ketch list                   # installed and available packages
ketch upgrade                # every unpinned package to its latest release
ketch uninstall repo         # remove it again
```

`ketch --help` and `ketch <command> --help` list every option. The command set also includes `update`, `outdated`, `info`, `search`, `pin`, `rollback`, `doctor`, `self`, and others.

Search trims Unicode whitespace. The CLI rejects an empty query, while an empty desktop search browses known packages.

## Documentation

- [Documentation map](docs/Home.md): every note; `docs/` is an Obsidian vault.
- [Building](docs/building.md): toolchain, mise setup and tasks, shared builds, Gradle and packaging, tests.
- [Architecture](docs/architecture.md): modules and how they fit together.
- [Contributing](docs/contributing.md): rules for changes.
- Desktop end-to-end screenshots: `mise run e2e` (see [Building](docs/building.md)).

## Releasing

The version has one source: `VERSION` in `ketch-core/src/commonMain/kotlin/ketch/core/Version.kt`.
Bump it through a PR, then run the `release` workflow on `main` with `dry-run` off. It tests,
links and smoke-tests the macOS arm64, Linux x64 and Windows x64 binaries, and creates a draft prerelease
`v<VERSION>` on that main commit with the tarballs, their `.sha256` files and `SHA256SUMS`;
publishing the draft creates the tag. It refuses a version whose tag already exists. The pipeline
(`.github/workflows/ci.yml`, check `pipeline / gate`) builds and tests Linux first, then macOS and
Windows in parallel. It runs on pushes to `main`, pull requests and manual dispatches.

## License

No license file is present in this repository. Desktop package metadata records
`GPL-3.0-or-later OR royalty-free OR commercial licence`.

## SonarCloud

CI-based static analysis runs with the organization-provided `SONAR_TOKEN` on
main pushes and same-repository non-Dependabot pull requests. Automatic Analysis
must be disabled before enabling this workflow. Fork PRs are not given the token.
No coverage report is imported; existing test gates remain independent.
Kotlin source is analyzed without claiming native platform test coverage.
