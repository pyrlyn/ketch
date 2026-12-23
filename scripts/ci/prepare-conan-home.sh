#!/usr/bin/env bash
# Pre-create Conan's package storage so two parallel `conan install` tasks do not race on
# first-use mkdir. Conan 2 creates $CONAN_HOME/p with a TOCTOU mkdir; on Windows that fails
# with WinError 183 (ERROR_ALREADY_EXISTS) even when the directory already exists.
set -euo pipefail
conan_home="${CONAN_HOME:-${HOME:?}/.conan2}"
mkdir -p "$conan_home/p"
