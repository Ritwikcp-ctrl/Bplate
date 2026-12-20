# bplate-kit

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
[![Node >=16](https://img.shields.io/badge/node-%3E%3D16-brightgreen.svg)](./package.json)

**Bplate-kit** (`bplate-kit`) is a drop-in, machine-enforced environment contract that makes any repository predictable and self-verifying for AI coding agents.

## Quick Start

**Option 1 — npx (Windows, macOS, Linux; no bash required for install):**

```bash
npx bplate-kit init /path/to/your-project
```

> Note: If `bplate-kit` is published under a scope (e.g. `@<your-scope>/bplate-kit`), run `npx @<your-scope>/bplate-kit init [target-dir]`.

**Option 2 — git clone (macOS, Linux):**

```bash
git clone https://github.com/<user>/bplate-kit /tmp/bplate-kit
/tmp/bplate-kit/kit/install.sh /path/to/your-project
```

> **Windows note:** `npx bplate-kit init` works natively on Windows; running `scripts/verify.sh` and `scripts/self-heal.sh` requires Git Bash or WSL.

## The 8 Enforced Rules

| # | Rule | Owner File | How It's Enforced |
| --- | --- | --- | --- |
| 1 | Linting & formatting | `configs/format/README.md` | `scripts/verify.sh` runs deterministic formatter and linter baselines in check mode. |
| 2 | Clean, modular architecture | `configs/lint/README.md` | Configures module and import-boundary lint rules checked on every `verify.sh` run. |
| 3 | Strong typing | `configs/types/README.md` | `scripts/verify.sh` runs strict static typechecks (`mypy --strict`, `tsc --noEmit`, `go vet`, `cargo check`). |
| 4 | Short, precise instructions | `AGENTS.md` | `scripts/verify.sh` enforces `AGENTS.md` `< 50` lines via `wc -l`. |
| 5 | Minimal hidden dependencies | `scripts/verify.sh` | Runs lint/contract checks forbidding wildcard imports, implicit globals, and suppression escapes. |
| 6 | Comprehensive tests | `configs/tests/README.md` | `scripts/verify.sh` runs the single-command test suite and fails on any error. |
| 7 | CI checks | `ci/workflow.yml` | Runs `./scripts/verify.sh` on every `push` and `pull_request` with zero duplicated commands. |
| 8 | Self-healing | `scripts/self-heal.sh` | Records human corrections into `templates/learning-log.md` and emits regression test/lint stubs. |

## What an Agent Does on First Run

- Reads `AGENTS.md`, `docs/ENVIRONMENT_CONTRACT.md`, and `templates/learning-log.md`.
- Checks `configs/{lint,format,types,tests}/README.md` for language-specific baselines.
- Implements changes within existing module boundaries using strict static types.
- Runs `./scripts/verify.sh` and fixes every failure before claiming completion.
- On any human correction, runs `./scripts/self-heal.sh "<mistake>"`, adds the regression rule/test, and commits.

## Comparison vs. Plain Rules Files

| Feature | Plain `AGENTS.md` / `.cursorrules` | `bplate-kit` |
| --- | --- | --- |
| Agent instructions | Prose advice only | `< 50` line imperative contract checked by `verify.sh` |
| Verification | Manual / ad-hoc commands | Single-command `./scripts/verify.sh` mirrored in `ci/workflow.yml` |
| Mistake retention | Repeated across sessions | `./scripts/self-heal.sh` writes durable rules + `learning-log.md` entries |
