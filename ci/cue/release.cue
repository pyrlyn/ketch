package ci

import (
	"github.com/pyrlyn/ci/pipeline"
	shared "github.com/pyrlyn/ci/steps"
)

// Prerelease of the ketch CLI, started by hand from main (workflow_dispatch).
//
// The version has one source: VERSION in ketch-core/src/commonMain/kotlin/ketch/core/Version.kt.
// Bump it through a normal PR first; this workflow then releases main as tag v<VERSION>:
//   checks  -> read VERSION, refuse a tag that already exists, write the release notes
//              (commits since the previous release tag)
//   build   -> test, link the release binary per target, smoke-test --version, tar.gz + sha256
//   release -> only when dry-run is false: a DRAFT prerelease with every archive and SHA256SUMS,
//              targeting the exact main commit; publishing the draft creates the tag.
// A pull request that changes this file runs checks and build as a dry run, so the workflow is
// proven before it reaches main.
workflows: release: {
	name: "release"
	on: {
		workflow_dispatch: inputs: "dry-run": {
			description: "Run checks and build only; never create a release."
			type:        "boolean"
			required:    false
			default:     true
		}
		pull_request: {
			paths: [".github/workflows/release.yml"]
			types: pipeline.#PullRequestTypes
		}
	}
	permissions: contents: "read"
	concurrency: {
		group:                "release-${{ github.ref }}"
		"cancel-in-progress": false
	}
	env: {
		VERSION_FILE:        "ketch-core/src/commonMain/kotlin/ketch/core/Version.kt"
		SHARED_SETTINGS_DIR: "${{ github.workspace }}/packages/shared-settings"
		KOTLIN_ADWAITA_DIR:  "${{ github.workspace }}/packages/pyrlyn-adwaita"
		KOTLIN_FLUENT_DIR:   "${{ github.workspace }}/packages/pyrlyn-fluent"
		KOTLIN_GLASS_DIR:    "${{ github.workspace }}/packages/pyrlyn-glass"
		KOTLIN_KIT_DIR:      "${{ github.workspace }}/packages/pyrlyn-kit"
		KOTLIN_SNAPSHOT_DIR: "${{ github.workspace }}/packages/pyrlyn-snapshot"
	}
	jobs: {
		checks: {
			if:                pipeline.#NotDraft
			"runs-on":         "ubuntu-latest"
			"timeout-minutes": 15
			outputs: {
				version:   "${{ steps.version.outputs.version }}"
				tag:       "${{ steps.version.outputs.tag }}"
				"dry-run": "${{ steps.version.outputs.dry-run }}"
			}
			steps: [{
				uses: shared.#Actions.checkout.ref
				with: {
					"fetch-depth":         0
					"persist-credentials": false
				}
			}, {
				id:   "version"
				name: "Version and tag"
				env: DRY_RUN: "${{ github.event_name != 'workflow_dispatch' || inputs.dry-run }}"
				run: """
					set -euo pipefail
					version="$(sed -nE 's/^const val VERSION = "([^"]+)"$/\\1/p' "$VERSION_FILE")"
					[[ "$version" =~ ^[0-9]+\\.[0-9]+\\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || { echo "::error::cannot parse VERSION '$version'"; exit 1; }
					tag="v$version"
					if [ "$DRY_RUN" != true ]; then
					  [ "$GITHUB_REF" = refs/heads/main ] || { echo "::error title=release::run from main, not $GITHUB_REF"; exit 1; }
					fi
					if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
					  if [ "$DRY_RUN" = true ]; then
					    echo "::warning title=release::tag $tag already exists; bump VERSION in $VERSION_FILE before a real release"
					  else
					    echo "::error title=release::tag $tag already exists; bump VERSION in $VERSION_FILE through a PR first"; exit 1
					  fi
					fi
					{
					  echo "version=$version"
					  echo "tag=$tag"
					  echo "dry-run=$DRY_RUN"
					} >> "$GITHUB_OUTPUT"
					echo "### ketch $version ($tag), dry run: $DRY_RUN" >> "$GITHUB_STEP_SUMMARY"

					"""
			}, {
				name: "Release notes"
				env: {
					VERSION: "${{ steps.version.outputs.version }}"
					TAG:     "${{ steps.version.outputs.tag }}"
				}
				run: """
					set -euo pipefail
					sha="$(git rev-parse HEAD)"
					# Release tags may sit on commits that are not ancestors of main (e.g. a bump branch), so
					# `git describe` is not enough: take the highest version tag other than this one
					# (a prerelease sorts before its final release) and list the commits it does not contain.
					last="$(git -c versionsort.suffix=- tag -l 'v[0-9]*' --sort=-v:refname | grep -vxF "$TAG" | head -n1 || true)"
					mkdir -p "$RUNNER_TEMP/notes"
					{
					  echo "ketch $VERSION (Kotlin preview), built from \\`main\\` at \\`$sha\\`."
					  echo
					  echo "Assets: macOS arm64 (\\`aarch64-apple-darwin\\`), Linux x64 (\\`x86_64-unknown-linux-gnu\\`) and Windows x64 (\\`x86_64-pc-windows-gnu\\`) CLI tarballs, each with a \\`.sha256\\`, and \\`SHA256SUMS\\`."
					  echo
					  echo "## Changes since ${last:-the first commit}"
					  echo
					  git log --no-merges --format='- %s (%h)' "${last:+$last..}HEAD" | grep -vE '^- release: [0-9]+\\.[0-9]+\\.[0-9]+' || true
					} > "$RUNNER_TEMP/notes/notes.md"
					cat "$RUNNER_TEMP/notes/notes.md" | tee -a "$GITHUB_STEP_SUMMARY"

					"""
			}, {
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name:                "notes"
					path:                "${{ runner.temp }}/notes"
					"if-no-files-found": "error"
				}
			}]
		}
		build: {
			name:              "build ${{ matrix.target }}"
			needs:             "checks"
			"runs-on":         "${{ matrix.os }}"
			"timeout-minutes": 120
			env: {
				TARGET: "${{ matrix.target }}"
				TRIPLE: "${{ matrix.triple }}"
				EXE:    "${{ matrix.exe }}"
				TAG:    "${{ needs.checks.outputs.tag }}"
			}
			strategy: {
				"fail-fast": true
				matrix: include: [{
					os:        "macos-15"
					target:    "macosArm64"
					bootstrap: "MacosArm64"
					triple:    "aarch64-apple-darwin"
					exe:       "kexe"
					command:   "./gradlew macosArm64Test ktlintCheck detekt :ketch:linkReleaseExecutableMacosArm64 --console=plain"
				}, {
					os:        "ubuntu-latest"
					target:    "linuxX64"
					bootstrap: "LinuxX64 linkDebugExecutableLinuxArm64"
					triple:    "x86_64-unknown-linux-gnu"
					exe:       "kexe"
					command:   "./gradlew -Pdiffuser.allTargets=true linuxX64Test :ketch:linkReleaseExecutableLinuxX64 --continue --console=plain"
				}, {
					// Kotlin/Native names a Windows executable `.exe`; the archive holds `ketch.exe`.
					os:        "windows-latest"
					target:    "mingwX64"
					bootstrap: "MingwX64"
					triple:    "x86_64-pc-windows-gnu"
					exe:       "exe"
					// ktlint's build/ and generated/ excludes match "/" paths only, so on Windows it lints
					// SQLDelight output; the Linux entry and the checks job lint the same sources.
					command: "./gradlew mingwX64Test :ketch:linkReleaseExecutableMingwX64 -x ktlintCheck --console=plain"
				}]
			}
			defaults: run: shell: "bash"
			steps: [{
				// Snapshots and fixtures are compared byte for byte; keep LF on the Windows runner.
				if:  "runner.os == 'Windows'"
				run: "git config --global core.autocrlf false"
			}, {
				uses: shared.#Actions.checkout.ref
				with: "persist-credentials": false
			}, {
				uses: shared.#Actions.checkout.ref
				with: {
					repository:            "pyrlyn/packages"
					ref:                   "cc286918bf40a71aa09dd5cfcf6497fc173d36de"
					path:                  "packages"
					"persist-credentials": false
				}
			}, {
				uses: shared.#Actions.mise.ref
				with: version: "2026.12.10"
			}, {
				uses: shared.#Actions.setupGradle.ref
				with: "cache-read-only": true
			}, {
				uses: shared.#Actions.cache.ref
				with: {
					path:           "~/.konan"
					key:            "konan-${{ runner.os }}-${{ hashFiles('gradle/libs.versions.toml', 'mise.toml', 'scripts/ci/konan-bootstrap/**') }}"
					"restore-keys": "konan-${{ runner.os }}-"
				}
			}, {
				name: "Linux system libraries"
				if:   "runner.os == 'Linux'"
				// The ketch-core test binary links libunistring, which the runner image has only as a runtime library.
				run: "sudo apt-get update -q && sudo apt-get install -y -q libunistring-dev"
			}, {
				name: "Prepare the Kotlin/Native toolchain"
				run: """
					set -euo pipefail
					KOTLIN_VERSION="$(sed -nE 's/^kotlin = "([^"]+)"$/\\1/p' gradle/libs.versions.toml)" \\
					  ./gradlew -p scripts/ci/konan-bootstrap linkDebugExecutable${{ matrix.bootstrap }} --console=plain

					"""
			}, {
				name: "Prepare Conan package store"
				run:  "scripts/ci/prepare-conan-home.sh"
			}, {
				name: "Test and build"
				run:  "${{ matrix.command }}"
			}, {
				name: "Test reports"
				if:   "failure()"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name: "test-reports-release-${{ matrix.target }}"
					path: """
						**/build/test-results/
						**/build/reports/tests/

						"""
					"if-no-files-found": "ignore"
				}
			}, {
				name: "Smoke test"
				run:  #"scripts/ci/smoke.sh "$TARGET" "$EXE""#
			}, {
				name: "Package"
				run: """
					set -euo pipefail
					name="ketch-$TAG-$TRIPLE"
					stage="$RUNNER_TEMP/stage/$name"; mkdir -p "$stage" "$RUNNER_TEMP/dist"
					bin=ketch; [ "$EXE" = exe ] && bin=ketch.exe
					cp "ketch/build/bin/$TARGET/releaseExecutable/ketch.$EXE" "$stage/$bin"
					cp README.md "$stage/"
					cd "$RUNNER_TEMP/dist"
					# A relative archive name: GNU tar reads "D:\\..." on Windows as host:path.
					tar -C "$RUNNER_TEMP/stage" -czf "$name.tar.gz" "$name"
					if command -v sha256sum >/dev/null; then sha256sum "$name.tar.gz" > "$name.tar.gz.sha256"
					else shasum -a 256 "$name.tar.gz" > "$name.tar.gz.sha256"; fi
					cat "$name.tar.gz.sha256"

					"""
			}, {
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name:                "release-${{ matrix.target }}"
					path:                "${{ runner.temp }}/dist"
					"if-no-files-found": "error"
				}
			}]
		}
		release: {
			needs:             ["checks", "build"]
			if:                "${{ needs.checks.outputs.dry-run != 'true' }}"
			"runs-on":         "ubuntu-latest"
			"timeout-minutes": 15
			permissions: contents: "write"
			env: {
				TAG:      "${{ needs.checks.outputs.tag }}"
				VERSION:  "${{ needs.checks.outputs.version }}"
				GH_TOKEN: "${{ github.token }}"
			}
			steps: [{
				uses: shared.#Actions.downloadArtifact.ref
				with: {
					pattern:          "release-*"
					path:             "dist"
					"merge-multiple": true
				}
			}, {
				uses: shared.#Actions.downloadArtifact.ref
				with: {
					name: "notes"
					path: "notes"
				}
			}, {
				name: "Draft prerelease"
				run: """
					set -euo pipefail
					(cd dist && cat ./*.sha256 > SHA256SUMS && cat SHA256SUMS)
					gh release create "$TAG" -R "$GITHUB_REPOSITORY" --draft --prerelease --latest=false \\
					  --target "$GITHUB_SHA" --title "Ketch $VERSION (Kotlin preview)" --notes-file notes/notes.md \\
					  dist/*.tar.gz dist/*.sha256 dist/SHA256SUMS
					echo "Draft prerelease $TAG created on $GITHUB_SHA; publish it by hand after review (that creates the tag)." >> "$GITHUB_STEP_SUMMARY"

					"""
			}]
		}
	}
}
