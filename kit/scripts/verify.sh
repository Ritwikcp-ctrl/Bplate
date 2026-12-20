#!/usr/bin/env bash
# Usage: ./scripts/verify.sh — single-command lint, format, typecheck, test, and contract verifier
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

CONFIGURED_LANG="{{LANG}}"
PASSED=0
SKIPPED=0
FAILED=0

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

run_check() {
  local name="$1"
  shift
  local out
  if out="$("$@" 2>&1)"; then
    printf "PASS: %s\n" "$name"
    PASSED=$((PASSED + 1))
  else
    printf "FAIL: %s\n" "$name"
    printf "%s\n" "$out" | tail -n 30
    FAILED=$((FAILED + 1))
  fi
}

warn_skip() {
  local name="$1"
  local reason="$2"
  printf "WARN: %s skipped (%s)\n" "$name" "$reason"
  SKIPPED=$((SKIPPED + 1))
}

check_agents_line_limit() {
  local agents_file="$ROOT_DIR/AGENTS.md"
  if [ ! -f "$agents_file" ]; then
    printf "AGENTS.md is missing\n"
    return 1
  fi
  local lines
  lines="$(wc -l < "$agents_file" | tr -d ' ')"
  if [ "$lines" -ge 50 ]; then
    printf "AGENTS.md has %s lines (must be < 50)\n" "$lines"
    return 1
  fi
}

check_contract_files() {
  local f
  for f in \
    "$ROOT_DIR/docs/ENVIRONMENT_CONTRACT.md" \
    "$ROOT_DIR/configs/lint/README.md" \
    "$ROOT_DIR/configs/format/README.md" \
    "$ROOT_DIR/configs/types/README.md" \
    "$ROOT_DIR/configs/tests/README.md" \
    "$ROOT_DIR/templates/learning-log.md"; do
    if [ ! -s "$f" ]; then
      printf "Missing or empty contract file: %s\n" "$f"
      return 1
    fi
  done
  if ! grep -q "^| Date | Mistake |" "$ROOT_DIR/templates/learning-log.md"; then
    printf "templates/learning-log.md is missing required table header\n"
    return 1
  fi
}

check_gofmt() {
  local unformatted
  unformatted="$(gofmt -l .)"
  if [ -n "$unformatted" ]; then
    printf "%s\n" "$unformatted"
    return 1
  fi
}

has_npm_test_script() {
  [ -f "$ROOT_DIR/package.json" ] && grep -q '"test"[[:space:]]*:' "$ROOT_DIR/package.json"
}

run_check "contract:AGENTS.md(<50 lines)" check_agents_line_limit
run_check "contract:files" check_contract_files

LANG="$CONFIGURED_LANG"
case "$LANG" in
  python|javascript|typescript|go|rust) ;;
  *) LANG="$(detect_lang)" ;;
esac
printf "INFO: language=%s\n" "$LANG"

case "$LANG" in
  python)
    if command -v ruff >/dev/null 2>&1; then
      run_check "lint(ruff)" ruff check .
      run_check "format(ruff)" ruff format --check .
    else
      warn_skip "lint" "missing tool: ruff"
      if command -v black >/dev/null 2>&1; then
        run_check "format(black)" black --check .
      else
        warn_skip "format" "missing tool: ruff/black"
      fi
    fi
    if command -v mypy >/dev/null 2>&1; then
      run_check "types(mypy)" mypy --strict .
    else
      warn_skip "types" "missing tool: mypy"
    fi
    if command -v pytest >/dev/null 2>&1; then
      run_check "tests(pytest)" pytest -q
    else
      warn_skip "tests" "missing tool: pytest"
    fi
    ;;
  typescript)
    if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/eslint" ]; then
      run_check "lint(eslint)" npx --no-install eslint .
    elif command -v eslint >/dev/null 2>&1; then
      run_check "lint(eslint)" eslint .
    else
      warn_skip "lint" "missing tool: eslint"
    fi
    if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/prettier" ]; then
      run_check "format(prettier)" npx --no-install prettier --check .
    elif command -v prettier >/dev/null 2>&1; then
      run_check "format(prettier)" prettier --check .
    else
      warn_skip "format" "missing tool: prettier"
    fi
    if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/tsc" ]; then
      run_check "types(tsc)" npx --no-install tsc --noEmit
    elif command -v tsc >/dev/null 2>&1; then
      run_check "types(tsc)" tsc --noEmit
    else
      warn_skip "types" "missing tool: tsc"
    fi
    if command -v npm >/dev/null 2>&1 && has_npm_test_script; then
      run_check "tests(npm)" npm test
    else
      warn_skip "tests" "missing npm or test script"
    fi
    ;;
  javascript)
    if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/eslint" ]; then
      run_check "lint(eslint)" npx --no-install eslint .
    elif command -v eslint >/dev/null 2>&1; then
      run_check "lint(eslint)" eslint .
    else
      warn_skip "lint" "missing tool: eslint"
    fi
    if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/prettier" ]; then
      run_check "format(prettier)" npx --no-install prettier --check .
    elif command -v prettier >/dev/null 2>&1; then
      run_check "format(prettier)" prettier --check .
    else
      warn_skip "format" "missing tool: prettier"
    fi
    if [ -f "$ROOT_DIR/tsconfig.json" ] || [ -f "$ROOT_DIR/jsconfig.json" ]; then
      if command -v npx >/dev/null 2>&1 && [ -x "$ROOT_DIR/node_modules/.bin/tsc" ]; then
        run_check "types(tsc)" npx --no-install tsc --noEmit --allowJs --checkJs --strict
      elif command -v tsc >/dev/null 2>&1; then
        run_check "types(tsc)" tsc --noEmit --allowJs --checkJs --strict
      else
        warn_skip "types" "missing tool: tsc"
      fi
    else
      warn_skip "types" "missing tsconfig.json/jsconfig.json for checkJs"
    fi
    if command -v npm >/dev/null 2>&1 && has_npm_test_script; then
      run_check "tests(npm)" npm test
    else
      warn_skip "tests" "missing npm or test script"
    fi
    ;;
  go)
    if command -v golangci-lint >/dev/null 2>&1; then
      run_check "lint(golangci-lint)" golangci-lint run
    else
      warn_skip "lint" "missing tool: golangci-lint"
    fi
    if command -v gofmt >/dev/null 2>&1; then
      run_check "format(gofmt)" check_gofmt
    else
      warn_skip "format" "missing tool: gofmt"
    fi
    if command -v go >/dev/null 2>&1; then
      run_check "types(go vet)" go vet ./...
      run_check "tests(go test)" go test ./...
    else
      warn_skip "types/tests" "missing tool: go"
    fi
    ;;
  rust)
    if command -v cargo >/dev/null 2>&1; then
      run_check "lint(clippy)" cargo clippy --all-targets -- -D warnings
      run_check "format(rustfmt)" cargo fmt --check
      run_check "types(cargo check)" cargo check --all-targets
      run_check "tests(cargo test)" cargo test --quiet
    else
      warn_skip "rust toolchain" "missing tool: cargo"
    fi
    ;;
  *)
    warn_skip "toolchain" "TODO(lang): unsupported language; configure configs/ and scripts/verify.sh"
    ;;
esac

printf "Summary: %d passed, %d skipped, %d failed\n" "$PASSED" "$SKIPPED" "$FAILED"
if [ "$FAILED" -ne 0 ]; then
  exit 1
fi
