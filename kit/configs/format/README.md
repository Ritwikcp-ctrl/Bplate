# Format Baseline

Detected language: `{{LANG}}`

| Language | Config File | Strict Baseline |
| --- | --- | --- |
| `python` | `pyproject.toml` | `ruff format --check .` or `black --check .` (deterministic formatting) |
| `typescript` | `.prettierrc` | `prettier --check .` (single style, no overrides) |
| `javascript` | `.prettierrc` | `prettier --check .` (single style, no overrides) |
| `go` | (built-in) | `gofmt -l .` (must emit zero unformatted files) |
| `rust` | `rustfmt.toml` | `cargo fmt --check` (enforced canonical style) |

Unsupported language: `TODO(lang): add a baseline for {{LANG}}.`
