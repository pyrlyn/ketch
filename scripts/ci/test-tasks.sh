#!/usr/bin/env bash
# Check the actual Gradle graph selected by the documented macOS test command.
set -euo pipefail
cd "$(dirname "$0")/../.."
graph="$(mise run --shell 'bash -c' test -- --dry-run --console=plain)"
for task in :desktop:test :ketch-wire:jvmTest :ketch-wire:macosArm64Test :ketch-core:macosArm64Test :ketch:macosArm64Test; do
    grep -qF "$task " <<<"$graph" || { echo "mise run test missed $task" >&2; exit 1; }
done
