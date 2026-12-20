# AGENTS.md

Read `docs/ENVIRONMENT_CONTRACT.md` and `templates/learning-log.md` before starting any work.

## Rules

1. Put code in the one obvious place for it. New top-level structure requires updating `docs/ENVIRONMENT_CONTRACT.md`.
2. Make every dependency, import, and side effect explicit. No magic, no action-at-a-distance.
3. Use static types everywhere. No `any`, `dynamic`, `type: ignore`, or untyped escapes; types are the contract.
4. Before claiming any task is done, run `./scripts/verify.sh`; it MUST exit 0. If it fails, fix and re-run.
5. If a human corrects your work, run `./scripts/self-heal.sh "<describe the mistake>"` and commit the resulting artifact (test, lint rule, or `templates/learning-log.md` entry). Never repeat a corrected mistake.

## Do Not

- Do not add hidden dependencies, implicit globals, or wildcard imports.
- Do not bypass lint or format rules (`noqa`, `eslint-disable`, `@ts-ignore`, `#[allow(...)]`).
- Do not skip, weaken, or delete failing tests.
- Do not edit `ci/workflow.yml` or `scripts/verify.sh` to make a failing check pass.
- Do not create files outside the established project layout.
- Do not grow this file to 50 or more lines.
