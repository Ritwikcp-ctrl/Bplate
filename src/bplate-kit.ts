// Usage: import "../lib/bplate-kit.js"; — compiled CLI entrypoint

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { init } from "./install.js";

process.stdout.on("error", (err: NodeJS.ErrnoException): void => {
  if (err.code === "EPIPE") process.exit(0);
  throw err;
});

function readPackageVersion(pkgUrl: URL): string {
  const parsed: unknown = JSON.parse(fs.readFileSync(pkgUrl, "utf8"));
  if (
    typeof parsed === "object" &&
    parsed !== null &&
    "version" in parsed &&
    typeof parsed.version === "string"
  ) {
    return parsed.version;
  }
  throw new Error("Invalid package.json: missing string version");
}

const version = readPackageVersion(new URL("../package.json", import.meta.url));
const kitRoot = fileURLToPath(new URL("../kit", import.meta.url));

const HELP = `bplate-kit v${version} — drop-in quality contract for AI coding agents

Usage (npx):
  npx bplate-kit init [target-dir]   Install kit into target-dir (default: current directory)
  npx bplate-kit --help              Show this help message
  npx bplate-kit --version           Show version

Usage (git clone):
  git clone https://github.com/<user>/bplate-kit /tmp/bplate-kit
  /tmp/bplate-kit/kit/install.sh /path/to/project
`;

const args: string[] = process.argv.slice(2);
const cmd: string | undefined = args[0];

if (!cmd || cmd === "--help" || cmd === "-h") {
  process.stdout.write(HELP);
  process.exit(0);
}

if (cmd === "--version" || cmd === "-v") {
  process.stdout.write(`${version}\n`);
  process.exit(0);
}

if (cmd !== "init" || args.length > 2) {
  process.stderr.write(HELP);
  process.exit(1);
}

const targetArg: string = args[1] ?? process.cwd();
const target: string = path.resolve(targetArg);

try {
  init(target, kitRoot);
} catch (err: unknown) {
  const message = err instanceof Error ? err.message : String(err);
  process.stderr.write(`✗ Install failed: ${message}\n`);
  process.exit(1);
}
