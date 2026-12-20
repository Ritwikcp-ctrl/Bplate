#!/usr/bin/env bash
# Usage: ./install.sh <target-project-dir> — idempotently installs kit/ files into target project
set -euo pipefail

if [ "$#" -ne 1 ] || [ -z "${1:-}" ]; then
  printf "Usage: %s <target-project-dir>\n" "$0" >&2
  exit 1
fi

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_ARG="$1"

if [ ! -d "$TARGET_ARG" ]; then
  printf "Error: target directory does not exist: %s\n" "$TARGET_ARG" >&2
  exit 1
fi

if [ ! -w "$TARGET_ARG" ]; then
  printf "Error: target directory is not writable: %s\n" "$TARGET_ARG" >&2
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_ARG" && pwd)"
TIMESTAMP="$(date -u +%Y-%m-%dT%H-%M-%SZ)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

LANG_DETECTED="$(bash "$KIT_DIR/detect.sh" "$TARGET_DIR")"

render_file() {
  local src="$1"
  local rel="$2"
  local out="$3"
  case "$rel" in
    *.md|*.yml|*.sh)
      if [ "$LANG_DETECTED" = "unknown" ]; then
        sed "s/{{LANG}}/TODO(lang)/g" "$src" > "$out"
      else
        sed -e "s/{{LANG}}/${LANG_DETECTED}/g" -e "/^[[:space:]]*# TODO(lang):/d" "$src" > "$out"
      fi
      ;;
    *)
      cp "$src" "$out"
      ;;
  esac
}

install_file() {
  local rendered="$1"
  local rel="$2"
  local mode="$3"
  local dst="$TARGET_DIR/$rel"

  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if cmp -s "$rendered" "$dst" 2>/dev/null; then
      return 0
    fi
    local backup="${dst}.bak.${TIMESTAMP}"
    mv "$dst" "$backup"
    printf "~ updated %s (backed up -> %s)\n" "$rel" "$backup"
  else
    printf "+ created %s\n" "$rel"
  fi

  cp "$rendered" "$dst"
  chmod "$mode" "$dst"
}

while IFS= read -r rel; do
  case "$rel" in
    install.sh|detect.sh|AGENTS.md) continue ;;
  esac
  render_file "$KIT_DIR/$rel" "$rel" "$TMP_DIR/rendered"
  mode=0644
  case "$rel" in
    scripts/*.sh) mode=0755 ;;
  esac
  install_file "$TMP_DIR/rendered" "$rel" "$mode"
done < <(cd "$KIT_DIR" && find . -type f | sed 's|^\./||' | sort)

render_file "$KIT_DIR/AGENTS.md" "AGENTS.md" "$TMP_DIR/agents"
for mirror in AGENTS.md CLAUDE.md .cursorrules .github/copilot-instructions.md; do
  install_file "$TMP_DIR/agents" "$mirror" 0644
done

printf "Installed. Next: run ./scripts/verify.sh\n"
