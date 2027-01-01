---
title: Building
tags:
  - ketch
  - guide
---

# Building


Toolchain versions are pinned in [`mise.toml`](../mise.toml) at the repository root. Install
[mise](https://mise.jdx.dev/), then run `mise install` here: that provides JDK 21 (Temurin),
Gradle and Conan. The same Gradle tasks remain available through `./gradlew` once those tools are
on `PATH`.

On Windows, mise runs tasks with `cmd /c` by default, which cannot start `./gradlew` or the `scripts/ci` shell scripts. Use `mise run --shell 'bash -c' <task>` (Git bash). CI always passes that flag.


The build also needs six shared builds in the workspace's `packages/` (`../../packages/` from the
main checkout): `shared-settings` supplies the shared Kotlin/Native settings, ktlint, detekt and the
optional remote build cache; `pyrlyn-kit` supplies the TOML, YAML, semver, HTTP and SQLite
libraries; `pyrlyn-snapshot` supplies the snapshot assertions the tests use; `pyrlyn-glass`, `pyrlyn-fluent` and
`pyrlyn-adwaita` supply the components of the desktop app's macOS, Windows and Linux looks. Every directory above the build is searched for
`packages/`, so a nested worktree finds them too; set `SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`,
`KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`, `KOTLIN_FLUENT_DIR` or `KOTLIN_ADWAITA_DIR` when they live
elsewhere.

```bash
mise install
mise run build
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop
mise run package-dmg
```

`-Pdiffuser.allTargets=true` adds the Linux targets. `mise run release` links the shipped
release binary. `package-dmg` (or `package-deb`, `package-msi` on those hosts) builds the desktop app
with the release `ketch` inside; `mise run desktop` uses the same one and `:desktop:hotRun` the debug one,
unless `KETCH_EXE` names another.

The Kotlin/Native debug executable lives at `ketch/build/bin/<target>/debugExecutable/ketch.kexe`
(or `ketch.exe` on Windows), where `<target>` is `macosArm64`, `linuxX64`, `linuxArm64` or `mingwX64`.

## mise tasks

| Task | Runs |
| --- | --- |
| `mise install` | Installs the versions in `mise.toml` (JDK, Gradle, Conan). |
| `mise run build` | `./gradlew build`: compile, tests, ktlint, detekt. |
| `mise run test` | `./gradlew test allTests` runs the desktop, wire and native tests. On Linux, mise also passes `-Pdiffuser.allTargets=true`. |
| `mise run desktop` | `./gradlew :desktop:run`. |
| `mise run package-dmg` / `package-deb` / `package-msi` | The desktop app package, with the release `ketch` inside. |
| `mise run release` | `./gradlew :ketch:linkReleaseExecutableMacosArm64`: the shipped release binary, with full whole-program optimization. |
| `mise run release-fast` | The same link from the Kotlin/Native release binary cache; for development and CI only, never shipped. |
| `mise run lint` | `./gradlew ktlintCheck detekt` |
| `mise run format` | `./gradlew ktlintFormat` |
| `mise run e2e` | `./gradlew :desktop:e2e` |
| `mise run e2e-linux` | `desktop/e2e/linux/run.sh`: the same tests in a Docker image on Colima. |
| `mise run e2e-windows` | `desktop/e2e/windows/run.sh`: the same tests in the Parallels Windows VM. |
| `mise run ci-linux` / `ci-macos` / `ci-windows` | The platform CI Gradle commands (tests and the release link). |
| `mise run konan-bootstrap -- <tasks>` | Warms the Kotlin/Native toolchain. |
| `mise run install-test` | Runs [install.sh](../install.sh) against a stand-in release, without the network. |
| `mise run smoke -- <target> [exe]` | Checks the exact project version reported by the release CLI, allowing a separate channel label. |

## Tests

```bash
mise run build                 # everything: compile, tests, ktlint, detekt
mise run test                  # unit tests for the host's targets
mise run e2e                   # desktop app, real ketch, screenshot comparison
```

Tests never touch the real `HOME`: the build points `HOME` and `KETCH_HOME` at `build/test-home`
for every native test run, and no test uses the network.

`:desktop:e2e` is separate from `test` because it needs the linked `ketch` and compares screens
with references that are only valid on the system that recorded them (`desktop/e2e/references/<system>/`).
`mise run e2e-linux` runs the same tests in a Docker image on Colima, and
`mise run e2e-windows` in a Parallels Windows VM. `-Pe2e.record`, on any of the three, writes the references
instead of comparing. A failed comparison leaves `<screen>_compare.png` and `<screen>_actual.png`
in `desktop/build/e2e`.
