#!/usr/bin/env bash
# Usage: ./scripts/self-heal.sh "<mistake description>" [failing-cmd-or-file] — logs lesson and emits test/lint action
set -euo pipefail

if [ "$#" -lt 1 ] || [ -z "${1:-}" ]; then
  printf "Usage: %s \"<description of the mistake>\" [failing-command-or-file]\n" "$0" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOG_FILE="$ROOT_DIR/templates/learning-log.md"
CONFIGURED_LANG="{{LANG}}"

MISTAKE_RAW="$1"
CONTEXT_ARG="${2:-}"
STDIN_DATA=""
if [ ! -t 0 ]; then
  STDIN_DATA="$(cat)"
fi

detect_lang() {
  if [ -f "$ROOT_DIR/tsconfig.json" ]; then
    printf "typescript\n"
  elif [ -f "$ROOT_DIR/package.json" ]; then
    printf "javascript\n"
  elif [ -f "$ROOT_DIR/pyproject.toml" ] || [ -f "$ROOT_DIR/setup.py" ] || [ -f "$ROOT_DIR/requirements.txt" ]; then
    printf "python\n"
  elif [ -f "$ROOT_DIR/go.mod" ]; then
    printf "go\n"
  elif [ -f "$ROOT_DIR/Cargo.toml" ]; then
    printf "rust\n"
  else
    printf "unknown\n"
  fi
}

LANG_DETECTED="$CONFIGURED_LANG"
case "$LANG_DETECTED" in
  python|javascript|typescript|go|rust) ;;
  *) LANG_DETECTED="$(detect_lang)" ;;
esac

sanitize_cell() {
  printf "%s" "$1" | tr '\r\n' '  ' | sed 's/|/\\|/g; s/  */ /g; s/^ //; s/ $//'
}

CHANGED_FILE="$(printf "%s\n" "$STDIN_DATA" | sed -n 's|^+++ b/||p' | head -n 1 || true)"
if [ -z "$CHANGED_FILE" ] && [ -n "$CONTEXT_ARG" ] && [ -e "$ROOT_DIR/$CONTEXT_ARG" ]; then
  CHANGED_FILE="$CONTEXT_ARG"
fi

COMBINED="${MISTAKE_RAW} ${CONTEXT_ARG} ${STDIN_DATA}"
LOWER="$(printf "%s" "$COMBINED" | tr '[:upper:]' '[:lower:]')"
ACTION_TYPE="regression-test"
RULE_TEXT="Add a regression test covering this failure mode and re-run ./scripts/verify.sh."

if printf "%s" "$LOWER" | grep -Eq "any|dynamic|type|mypy|tsc|cast|untyped"; then
  ACTION_TYPE="type-rule"
  RULE_TEXT="Enforce strict static types (ban any/untyped escapes) and add a type-checked regression case."
elif printf "%s" "$LOWER" | grep -Eq "lint|format|unused|import|wildcard|style|noqa|eslint-disable|ts-ignore"; then
  ACTION_TYPE="lint-rule"
  RULE_TEXT="Enable or tighten a deterministic lint rule in configs/lint/README.md so CI rejects this pattern."
elif printf "%s" "$LOWER" | grep -Eq "env|secret|hidden|global|implicit|side effect|dependency"; then
  ACTION_TYPE="boundary-rule"
  RULE_TEXT="Require explicit dependency injection/parameters and add a lint or test check forbidding implicit state."
fi

TODAY="$(date -u +%Y-%m-%d)"
SAFE_MISTAKE="$(sanitize_cell "$MISTAKE_RAW")"
SAFE_RULE="$(sanitize_cell "$RULE_TEXT")"

if [ ! -f "$LOG_FILE" ]; then
  printf "| Date | Mistake | Durable rule/artifact that prevents it |\n| --- | --- | --- |\n" > "$LOG_FILE"
fi
printf "| %s | %s | %s |\n" "$TODAY" "$SAFE_MISTAKE" "$SAFE_RULE" >> "$LOG_FILE"

printf "Recorded in templates/learning-log.md: %s\n" "$SAFE_MISTAKE"
printf "Category: %s | Language: %s\n" "$ACTION_TYPE" "$LANG_DETECTED"
if [ -n "$CHANGED_FILE" ]; then
  printf "Detected target file: %s\n" "$CHANGED_FILE"
fi

STAMP="$(date -u +%Y%m%d)"
case "$LANG_DETECTED" in
  python)
    if [ "$ACTION_TYPE" = "lint-rule" ]; then
      printf "Next action: add rule in pyproject.toml [tool.ruff.lint] and re-run ./scripts/verify.sh\n"
    else
      printf "Next action: add regression test in tests/test_regression.py (for %s):\n" "${CHANGED_FILE:-target_module.py}"
      printf "  def test_prevent_%s() -> None:\n      # TODO: assert the corrected invariant\n      assert True\n" "$STAMP"
    fi
    ;;
  typescript|javascript)
    if [ "$ACTION_TYPE" = "lint-rule" ]; then
      printf "Next action: tighten rule in eslint.config.js and re-run ./scripts/verify.sh\n"
    else
      EXT="$( [ "$LANG_DETECTED" = "typescript" ] && printf "ts" || printf "js" )"
      printf "Next action: add regression test in tests/regression.test.%s:\n" "$EXT"
      printf "  it('prevents corrected mistake (%s)', () => {\n    // TODO: assert the corrected invariant\n  });\n" "$TODAY"
    fi
    ;;
  go)
    GO_TEST_TARGET="regression_test.go"
    if [ -n "$CHANGED_FILE" ]; then
      GO_TEST_TARGET="${CHANGED_FILE%.go}_test.go"
    fi
    printf "Next action: add regression test in %s:\n" "$GO_TEST_TARGET"
    printf "  func TestPrevent%s(t *testing.T) {\n\t// TODO: assert the corrected invariant\n  }\n" "$STAMP"
    ;;
  rust)
    printf "Next action: add #[test] in tests/regression.rs (or module #[cfg(test)]):\n"
    printf "  #[test]\n  fn prevents_%s() {\n      // TODO: assert the corrected invariant\n  }\n" "$STAMP"
    ;;
  *)
    printf "Next action: add a regression test or lint rule for [%s], run ./scripts/verify.sh, and commit.\n" "$ACTION_TYPE"
    ;;
esac
