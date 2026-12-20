#!/usr/bin/env bash
# Usage: ./detect.sh [target-project-dir] — detects python|javascript|typescript|go|rust|unknown
set -euo pipefail

TARGET_DIR="${1:-.}"

if [ ! -d "$TARGET_DIR" ]; then
  printf "Error: target directory does not exist: %s\n" "$TARGET_DIR" >&2
  exit 1
fi

if [ -f "$TARGET_DIR/tsconfig.json" ]; then
  printf "typescript\n"
elif [ -f "$TARGET_DIR/package.json" ]; then
  printf "javascript\n"
elif [ -f "$TARGET_DIR/pyproject.toml" ] || [ -f "$TARGET_DIR/setup.py" ] || [ -f "$TARGET_DIR/requirements.txt" ]; then
  printf "python\n"
elif [ -f "$TARGET_DIR/go.mod" ]; then
  printf "go\n"
elif [ -f "$TARGET_DIR/Cargo.toml" ]; then
  printf "rust\n"
else
  printf "unknown\n"
fi
