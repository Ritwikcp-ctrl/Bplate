# Lint Baseline

Detected language: `{{LANG}}`

| Language | Config File | Strict Baseline |
| --- | --- | --- |
| `python` | `pyproject.toml` | `ruff check .` (`E,F,I,B,UP,N,TID,BLE,PGH`; ban `import *`, `noqa`, bare `except`) |
| `typescript` | `eslint.config.js` | `eslint .` (`strictTypeChecked`, `ban-ts-comment`, explicit import boundaries) |
| `javascript` | `eslint.config.js` | `eslint .` (`eslint:recommended`, `no-implicit-globals`, no `eslint-disable`) |
| `go` | `.golangci.yml` | `golangci-lint run` (`errcheck`, `govet`, `staticcheck`, `unused`, `revive`) |
| `rust` | `Cargo.toml` | `cargo clippy --all-targets -- -D warnings` (forbid `#[allow(clippy::all)]`) |

Unsupported language: `TODO(lang): add a baseline for {{LANG}}.`
