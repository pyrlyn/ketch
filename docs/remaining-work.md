---
title: Remaining work
tags:
  - ketch
  - reference
---

# Remaining work

As of 2026-12-31 the port to Kotlin/Native is usable: v0.0.4 is the current preview, with binaries
for macOS arm64, Linux x64 and Windows x64. The items below stand between it and a stable release.
The task cards in [plan](../plan/README.md) stay the record of detail; this note only collects what
is still open. Work that is not a task yet is in [roadmap](../roadmap.md).

## P1: blocks the next release or keeps main red

- [ ] **Get the macOS checks to run again.** The last commits on `main` are not verified on macOS,
  because `test macosArm64` waits about an hour for a runner and is cancelled. Done when the
  pipeline finishes green on the head of `main`, macOS included; the runner name in [[CI]] matches
  the workflow (`macos-26`, the note says `macos-15`). Depends on: an available macOS runner.
  Source: [run 52745970063](https://github.com/pyrlyn/ketch/actions/runs/52745970063).
- [ ] **Finish the desktop end-to-end screenshot tests (T22).** Prove that the app and the real
  `ketch` work together on macOS, Linux and Windows, and notice when a screen changes. Done when
  `./gradlew :desktop:e2e` passes on all three systems against the current screens; a deliberate
  change to a screen fails it with a diff; two recordings in a row give identical images; it is
  decided whether the suite runs in CI, and the card is closed. Source: [T22](../plan/T22/task.md).

## P2: planned scope

- [ ] **Release artefacts, install scripts and user docs (T15).** A user can install, upgrade and
  read the reference without building from source. Done when `ketch self upgrade` accepts the
  published artefacts; install scripts for Unix and Windows exist, with their tests; the manifest
  and registry references are published under `docs/`, where the headers that the CLI writes already
  point; a Linux arm64 binary is published, or the README stops listing it. Source:
  [T15](../plan/T15/task.md).
- [ ] **Verify publisher signatures (T14).** Packages whose policy requires a signature can be
  installed; today such a policy is refused. Done when the choice between C libraries and own
  modules is recorded in [plan/README.md](../plan/README.md); sigstore bundles, minisign and OpenPGP
  signatures are verified; the ported `trust` tests pass. Source: [T14](../plan/T14/task.md).
- [ ] **Seat the macOS window buttons inside the Glass sidebar (T23).** The real window buttons sit
  clear inside the sidebar's rounded corner and still work. Done when a screenshot of the running
  window shows the buttons inside the corner; close, minimize, zoom and full screen work and every
  Glass control can be clicked; the measuring code and the `KETCH_TOOLBAR` switch are gone. Source:
  [T23](../plan/T23/task.md).
- [ ] **Choose a license.** The repository has no license file, while the desktop package metadata
  names three alternatives. Done when a `LICENSE` file states the terms; README and package metadata
  agree with it. Depends on: a decision of the maintainers. Source: [README, License](../README.md).
- [ ] **Concurrent install batches.** `ketch install` prepares several packages side by side
  (`--jobs`). Done when the path helpers it needs are thread-safe on native; `install.batch`
  prepares packages in parallel again. Depends on: thread-safe file-name helpers in the shared
  pyrlyn-kit. Source: [roadmap](../roadmap.md).

## P3: polish

- [ ] **Settle the review notes of Dec 27.** Five remarks of the last review are neither fixed nor
  declined. Done when `Version` equality agrees with its ordering, or the difference is documented;
  checksum files that disagree about an asset are reported by name; a later symlink member replaces
  an earlier file, or the refusal is pinned by a test; `onCancel` returns a handle that `call`
  disposes; the two suggested archive tests exist. Source:
  [review notes](../plan/review/2026-12-27-review-notes.md).
- [ ] **Settle the full-screen terminal UI.** The [roadmap](../roadmap.md) lists it as approved
  work, the decisions in [plan/README.md](../plan/README.md) say it is not ported. Done when one of
  the two texts is changed. Depends on: a decision of the maintainers. Source:
  [roadmap](../roadmap.md), [plan](../plan/README.md).

## In progress

- [#34](https://github.com/pyrlyn/ketch/issues/34): asset names of Kotlin/Native releases are
  matched to the right platform. The useful fix of the four; carries a stray progress file.
- [#36](https://github.com/pyrlyn/ketch/issues/36): SonarCloud workflow and settings.
- [#35](https://github.com/pyrlyn/ketch/issues/35) and
  [#37](https://github.com/pyrlyn/ketch/issues/37): build logs and version bumps of earlier
  previews.

## Open on paper, done in the code

- Card [T13](../plan/T13/task.md) (Windows): its three parts T13.1 to T13.3 are done; only the
  parent card is open.
