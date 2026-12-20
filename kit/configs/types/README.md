# Typechecking Baseline

Detected language: `{{LANG}}`

| Language | Config File | Strict Baseline |
| --- | --- | --- |
| `python` | `pyproject.toml` | `mypy --strict .` (`disallow_any_explicit = true`, no `ignore_errors`) |
| `typescript` | `tsconfig.json` | `tsc --noEmit` (`strict: true`, `noImplicitAny: true`, `noUncheckedIndexedAccess: true`) |
| `javascript` | `tsconfig.json` | `tsc --noEmit --allowJs --checkJs --strict` (JSDoc static checking) |
| `go` | `go.mod` | `go vet ./...` (built-in static type checking + vet) |
| `rust` | `Cargo.toml` | `cargo check --all-targets` (built-in compiler type enforcement) |

Unsupported language: `TODO(lang): add a baseline for {{LANG}}.`
