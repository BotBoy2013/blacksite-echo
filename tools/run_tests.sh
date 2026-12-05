#!/usr/bin/env bash
# Runs the headless test suite. Usage: tools/run_tests.sh [--filter=name]
set -euo pipefail
cd "$(dirname "$0")/.."
godot --headless --import >/dev/null 2>&1 || true
godot --headless -s res://tests/run_all.gd -- "$@"
