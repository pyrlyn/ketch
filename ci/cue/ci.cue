package ci

import (
	"github.com/pyrlyn/ci/pipeline"
	shared "github.com/pyrlyn/ci/steps"
)

// Pipeline for the ketch CLI: build, lint and test on every push to main and every pull request.
// ktlint and detekt run first, then Linux x64. When it is green, macOS arm64 and Windows x64 run in
// parallel. The final job `gate` (check name `pipeline / gate`) needs all of them. A failed job stops
// the rest.
//
// A pull request starts CI once, when it is opened or marked ready for review; drafts and later
// pushes start nothing. Comment `/ci` or `run ci` on the pull request to run it for the last commit
// (ci-command.yml). GitHub does not count such a run on the pull request, so `manual-result` copies
// its result to the commit.
//
// macOS arm64 runs lint and the macosArm64 tests; Linux x64 runs the linuxX64 tests and links the
// release binary; Windows x64 runs the mingwX64 tests and links the release binary (ktlint stays
// off on that host: its excludes match "/" paths only, so it would lint SQLDelight output).
// Shared builds come from pyrlyn/packages at a pinned tag. Tool versions come from mise.toml;
// every command after mise install runs through `mise run`. `--shell 'bash -c'` is required
// on Windows: mise's default there is `cmd /c`, which cannot start `./gradlew` or `scripts/ci/*.sh`.
// The same flag is used on Linux and macOS so the steps stay identical. Project-level mise
// settings for the Windows shell are ignored (mise treats them as security-sensitive).
workflows: ci: {
	name: "pipeline"
	on: {
		push: branches:      ["main"]
		pull_request: types: pipeline.#PullRequestTypes
		workflow_dispatch: {}
	}
	permissions: contents: "read"
	concurrency: pipeline.#Concurrency
	env: {
		SHARED_SETTINGS_DIR: "${{ github.workspace }}/packages/shared-settings"
		KOTLIN_ADWAITA_DIR:  "${{ github.workspace }}/packages/pyrlyn-adwaita"
		KOTLIN_FLUENT_DIR:   "${{ github.workspace }}/packages/pyrlyn-fluent"
		KOTLIN_GLASS_DIR:    "${{ github.workspace }}/packages/pyrlyn-glass"
		KOTLIN_KIT_DIR:      "${{ github.workspace }}/packages/pyrlyn-kit"
		KOTLIN_SNAPSHOT_DIR: "${{ github.workspace }}/packages/pyrlyn-snapshot"
	}
	jobs: {
		workflows: pipeline.#Generated & {#stopRun: true}
		lint: {
			name:              "ktlint and detekt"
			"runs-on":         "ubuntu-latest"
			"timeout-minutes": 40
			if:                pipeline.#NotDraft
			permissions:       pipeline.#StopPermissions
			defaults: run: shell: "bash"
			steps: [{
				uses: shared.#Actions.checkout.ref
				with: "persist-credentials": false
			}, {
				uses: shared.#Actions.checkout.ref
				with: {
					repository: "pyrlyn/packages"
					// Pinned release tag; bump when ketch needs newer shared builds.
					ref:                   "cc286918bf40a71aa09dd5cfcf6497fc173d36de"
					path:                  "packages"
					"persist-credentials": false
				}
			}, {
				uses: "./.github/actions/ci-tools"
			}, {
				run: "mise run --shell 'bash -c' lint"
			}, pipeline.#StopRun]
		}
		linux: {
			name:              "test linuxX64"
			needs:             ["workflows", "lint"]
			"runs-on":         "ubuntu-latest"
			"timeout-minutes": 120
			defaults: run: shell: "bash"
			steps: [{
				uses: shared.#Actions.checkout.ref
				with: "persist-credentials": false
			}, {
				uses: shared.#Actions.checkout.ref
				with: {
					repository: "pyrlyn/packages"
					// Pinned release tag; bump when ketch needs newer shared builds.
					ref:                   "cc286918bf40a71aa09dd5cfcf6497fc173d36de"
					path:                  "packages"
					"persist-credentials": false
				}
			}, {
				uses: "./.github/actions/ci-tools"
			}, {
				name: "Linux system libraries"
				// The ketch-core test binary links libunistring, which the runner image has only as a runtime
				// library. mise has no apt/system-library backend, so this stays an apt package.
				run: "sudo apt-get update -q && sudo apt-get install -y -q libunistring-dev"
			}, {
				name: "Prepare the Kotlin/Native toolchain"
				run:  "mise run --shell 'bash -c' konan-bootstrap -- linkDebugExecutableLinuxX64 linkDebugExecutableLinuxArm64"
			}, {
				name: "Build and test"
				run:  "mise run --shell 'bash -c' ci-linux"
			}, {
				name: "Test reports"
				if:   "failure()"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name: "test-reports-linuxX64"
					path: """
						**/build/test-results/
						**/build/reports/tests/

						"""
					"if-no-files-found": "ignore"
				}
			}, {
				name: "Smoke test"
				run:  "mise run --shell 'bash -c' smoke -- linuxX64 kexe"
			}]
		}
		macos: {
			name:              "test macosArm64"
			needs:             ["linux"]
			"runs-on":         "macos-26"
			"timeout-minutes": 120
			permissions:       pipeline.#StopPermissions
			defaults: run: shell: "bash"
			steps: [{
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
				uses: "./.github/actions/ci-tools"
			}, {
				name: "Prepare the Kotlin/Native toolchain"
				run:  "mise run --shell 'bash -c' konan-bootstrap -- linkDebugExecutableMacosArm64"
			}, {
				name: "Build and test"
				run:  "mise run --shell 'bash -c' ci-macos"
			}, {
				name: "Test reports"
				if:   "failure()"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name: "test-reports-macosArm64"
					path: """
						**/build/test-results/
						**/build/reports/tests/

						"""
					"if-no-files-found": "ignore"
				}
			}, {
				name: "Smoke test"
				run:  "mise run --shell 'bash -c' smoke -- macosArm64 kexe"
			}, pipeline.#StopRun]
		}
		windows: {
			name:              "test mingwX64"
			needs:             ["linux"]
			"runs-on":         "windows-latest"
			"timeout-minutes": 120
			permissions:       pipeline.#StopPermissions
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
				uses: "./.github/actions/ci-tools"
			}, {
				name: "Prepare the Kotlin/Native toolchain"
				run:  "mise run --shell 'bash -c' konan-bootstrap -- linkDebugExecutableMingwX64"
			}, {
				name: "Build and test"
				run:  "mise run --shell 'bash -c' ci-windows"
			}, {
				name: "Test reports"
				if:   "failure()"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name: "test-reports-mingwX64"
					path: """
						**/build/test-results/
						**/build/reports/tests/

						"""
					"if-no-files-found": "ignore"
				}
			}, {
				name: "Smoke test"
				run:  "mise run --shell 'bash -c' smoke -- mingwX64 exe"
			}, pipeline.#StopRun]
		}
		gate: {
			name:              "gate"
			if:                "always() && (\(pipeline.#NotDraft))"
			needs:             ["workflows", "lint", "linux", "macos", "windows"]
			"runs-on":         "ubuntu-latest"
			"timeout-minutes": 5
			steps: [{
				name: "All required jobs passed"
				run: """
					set -euo pipefail
					echo "workflows=${{ needs.workflows.result }}"
					echo "lint=${{ needs.lint.result }}"
					echo "linux=${{ needs.linux.result }}"
					echo "macos=${{ needs.macos.result }}"
					echo "windows=${{ needs.windows.result }}"
					test "${{ needs.workflows.result }}" = success
					test "${{ needs.lint.result }}" = success
					test "${{ needs.linux.result }}" = success
					test "${{ needs.macos.result }}" = success
					test "${{ needs.windows.result }}" = success

					"""
			}]
		}
		"manual-result": pipeline.#ManualResult & {
			needs: ["workflows", "lint", "linux", "macos", "windows", "gate"]
		}
	}
}
