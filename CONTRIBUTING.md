# Contributing to bplate-kit

## Building TypeScript Sources

Edit `src/bplate-kit.ts` and `src/install.ts`, then compile to `lib/`:

```bash
npm install
npm run typecheck
npm run build
```

## Testing Locally

Test the CLI via `npm link`:

```bash
npm link
mkdir -p /tmp/test-proj && touch /tmp/test-proj/pyproject.toml
bplate-kit init /tmp/test-proj
```

Test the packed tarball exactly as `npx` runs it:

```bash
npm pack
npx ./bplate-kit-0.1.0.tgz init /tmp/test-proj
```

Test the bash installer directly:

```bash
./kit/install.sh /tmp/test-proj
```

## Adding a New Language

1. Add file-presence detection to `kit/detect.sh`.
2. Add the matching detection rule to `detectLanguage()` in `src/install.ts` and run `npm run build`.
3. Add the language's config file and strictest baseline to `kit/configs/{lint,format,types,tests}/README.md`.
4. Add check commands (lint, format, types, tests) to `kit/scripts/verify.sh` and snippet suggestions to `kit/scripts/self-heal.sh`.
5. Document any CI toolchain setup notes in `kit/ci/workflow.yml` if needed.

## Good First Issues

- Add native language support for Ruby (`Gemfile`), Java (`pom.xml` / `build.gradle`), or C# (`*.csproj`).
- Add `node --test` unit tests covering `lib/install.js` backup collisions and Windows path separators.
- Add a PowerShell wrapper (`verify.ps1`) option for Windows users without Git Bash/WSL.
