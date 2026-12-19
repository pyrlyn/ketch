#!/usr/bin/env bash
# Keep the documented push target in sync with the pipeline's branch filter.
set -euo pipefail
cd "$(dirname "$0")/../.."
branch="$(sed -nE 's/^    branches: \[([^]]+)\]$/\1/p' .github/workflows/ci.yml)"
[[ -n "$branch" ]] && grep -qF "pushes to \`$branch\`" README.md || {
    echo "README must name the pipeline's push branch ($branch)" >&2
    exit 1
}
