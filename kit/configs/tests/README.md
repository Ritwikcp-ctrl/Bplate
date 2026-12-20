# Test Baseline

Detected language: `{{LANG}}`

| Language | Config File | Single-Command Baseline |
| --- | --- | --- |
| `python` | `pyproject.toml` | `pytest -q` (fast, deterministic, zero network in unit tests) |
| `typescript` | `package.json` | `npm test` (`vitest run` or `jest --ci`, non-watch mode) |
| `javascript` | `package.json` | `npm test` (`vitest run` or `jest --ci`, non-watch mode) |
| `go` | `go.mod` | `go test ./...` (fail on any failing test or package error) |
| `rust` | `Cargo.toml` | `cargo test --quiet` (run all unit and integration tests) |

Unsupported language: `TODO(lang): add a baseline for {{LANG}}.`
