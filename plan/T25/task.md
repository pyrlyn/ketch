---
status: in progress
priority: P1
complexity: 4
readiness: 100%
agent: OpenAI / GPT-6
---

# T25. Review Ketch for functional regressions

Establish the host build baseline, compare core, CLI, wire and desktop behavior
with the documentation and Rust reference, and check the build and CI tasks.
Reproduce confirmed defects with failing tests, then fix each separately and
run its module tests. Repeat the baseline checks and report remaining gaps
and the pull request in the closing notes.
