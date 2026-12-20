# Environment Contract

This file is the single source of truth for repository quality gates.
Agents must read this contract before editing any file.
Every rule maps to one concrete owner file enforced mechanically — never by prose alone.

| # | Rule | Enforced by | How it's enforced |
| --- | --- | --- | --- |
| 1 | Linting & formatting | `configs/format/README.md` | Defines the deterministic formatter and lint baseline checked read-only by `scripts/verify.sh`. |
| 2 | Clean, modular architecture | `configs/lint/README.md` | Configures module and import-boundary lint rules enforced on every `scripts/verify.sh` run. |
| 3 | Strong typing | `configs/types/README.md` | Configures strict static typechecking (`mypy --strict`, `tsc --strict`, `go vet`, `cargo check`) run by `scripts/verify.sh`. |
| 4 | Short, precise agent instructions | `AGENTS.md` | Keeps instructions imperative and under 50 lines, enforced by `wc -l` in `scripts/verify.sh`. |
| 5 | Minimal hidden dependencies & implicit behavior | `scripts/verify.sh` | Executes contract and lint checks banning wildcard imports, implicit globals, and suppression escapes. |
| 6 | Comprehensive tests | `configs/tests/README.md` | Specifies the single-command test runner executed by `scripts/verify.sh` on every verification pass. |
| 7 | CI checks | `ci/workflow.yml` | Runs `./scripts/verify.sh` directly on every `push` and `pull_request` and fails loudly on any non-zero exit. |
| 8 | Self-healing | `scripts/self-heal.sh` | Records every human correction to `templates/learning-log.md` and emits the required test or lint rule stub. |
