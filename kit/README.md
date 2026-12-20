# Bplate-kit

Enforces deterministic linting, formatting, strict typing, modular boundaries, fast tests, CI parity, and self-healing logs.

## Install

```bash
npx bplate-kit init /path/to/your-project
# or: git clone https://github.com/<user>/bplate-kit /tmp/bplate-kit && /tmp/bplate-kit/kit/install.sh /path/to/your-project
```

## Agent Workflow

1. Read `AGENTS.md` and `docs/ENVIRONMENT_CONTRACT.md`.
2. Implement changes inside existing boundaries with strict static types and explicit dependencies.
3. Run `./scripts/verify.sh` and fix all failures before finishing.
4. On any human correction, run `./scripts/self-heal.sh "<mistake>"` and commit the resulting artifact.
