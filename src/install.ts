// Usage: import { init } from "./install.js"; init(targetDir, kitRoot);

import fs from "node:fs";
import path from "node:path";

export type DetectedLanguage =
  | "typescript"
  | "javascript"
  | "python"
  | "go"
  | "rust"
  | "unknown";

export interface InstallStats {
  created: number;
  updated: number;
  unchanged: number;
}

const EXCLUDED_FILES: ReadonlySet<string> = new Set(["install.sh", "detect.sh"]);
const TEMPLATE_EXTS: ReadonlySet<string> = new Set([".md", ".yml", ".sh"]);
const AGENT_MIRRORS: readonly string[] = [
  "AGENTS.md",
  "CLAUDE.md",
  ".cursorrules",
  ".github/copilot-instructions.md",
];

/**
 * Detect primary language in targetDir using the same marker order as kit/detect.sh.
 */
export function detectLanguage(targetDir: string): DetectedLanguage {
  const has = (name: string): boolean => fs.existsSync(path.join(targetDir, name));

  if (has("tsconfig.json")) return "typescript";
  if (has("package.json")) return "javascript";
  if (has("pyproject.toml") || has("setup.py") || has("requirements.txt")) return "python";
  if (has("go.mod")) return "go";
  if (has("Cargo.toml")) return "rust";
  return "unknown";
}

function collectFiles(rootDir: string, currentDir: string = rootDir): string[] {
  const results: string[] = [];
  for (const entry of fs.readdirSync(currentDir, { withFileTypes: true })) {
    const fullPath = path.join(currentDir, entry.name);
    const relPath = path.relative(rootDir, fullPath).split(path.sep).join("/");
    if (entry.isDirectory()) {
      results.push(...collectFiles(rootDir, fullPath));
    } else if (entry.isFile() && !EXCLUDED_FILES.has(relPath)) {
      results.push(relPath);
    }
  }
  return results.sort();
}

function renderContent(rawBuffer: Buffer, relPath: string, lang: DetectedLanguage): Buffer {
  const ext = path.extname(relPath);
  if (!TEMPLATE_EXTS.has(ext)) {
    return rawBuffer;
  }
  let text = rawBuffer.toString("utf8");
  if (lang === "unknown") {
    text = text.replace(/\{\{LANG\}\}/g, "TODO(lang)");
  } else {
    text = text.replace(/\{\{LANG\}\}/g, lang);
    text = text.replace(/^[ \t]*# TODO\(lang\):.*\r?\n/gm, "");
  }
  return Buffer.from(text, "utf8");
}

function installSingleFile(
  targetDir: string,
  relPath: string,
  contentBuf: Buffer,
  mode: number,
  timestamp: string,
  stats: InstallStats
): void {
  const destPath = path.join(targetDir, relPath);
  fs.mkdirSync(path.dirname(destPath), { recursive: true });

  if (fs.existsSync(destPath)) {
    const existing = fs.readFileSync(destPath);
    if (existing.equals(contentBuf)) {
      stats.unchanged += 1;
      return;
    }
    const backupRel = `${relPath}.bak.${timestamp}`;
    const backupPath = path.join(targetDir, backupRel);
    fs.renameSync(destPath, backupPath);
    fs.writeFileSync(destPath, contentBuf);
    if (process.platform !== "win32") {
      fs.chmodSync(destPath, mode);
    }
    stats.updated += 1;
    process.stdout.write(`~ updated ${relPath} (backed up → ${backupRel})\n`);
    return;
  }

  fs.writeFileSync(destPath, contentBuf);
  if (process.platform !== "win32") {
    fs.chmodSync(destPath, mode);
  }
  stats.created += 1;
  process.stdout.write(`+ created ${relPath}\n`);
}

/**
 * Idempotently install kitRoot files into targetDir.
 */
export function init(targetDir: string, kitRoot: string): void {
  if (!targetDir || !fs.existsSync(targetDir) || !fs.statSync(targetDir).isDirectory()) {
    throw new Error(`Target does not exist or is not a directory: ${targetDir}`);
  }
  if (!kitRoot || !fs.existsSync(kitRoot) || !fs.statSync(kitRoot).isDirectory()) {
    throw new Error(`Kit root does not exist or is not a directory: ${kitRoot}`);
  }

  fs.accessSync(targetDir, fs.constants.W_OK);

  const lang = detectLanguage(targetDir);
  const timestamp = new Date().toISOString().replace(/[:.]/g, "-");
  const stats: InstallStats = { created: 0, updated: 0, unchanged: 0 };

  const files = collectFiles(kitRoot);
  for (const relPath of files) {
    if (relPath === "AGENTS.md") {
      continue;
    }
    const raw = fs.readFileSync(path.join(kitRoot, relPath));
    const rendered = renderContent(raw, relPath, lang);
    const isScript = relPath.startsWith("scripts/") && relPath.endsWith(".sh");
    installSingleFile(targetDir, relPath, rendered, isScript ? 0o755 : 0o644, timestamp, stats);
  }

  const agentsBuf = renderContent(fs.readFileSync(path.join(kitRoot, "AGENTS.md")), "AGENTS.md", lang);
  for (const mirrorRel of AGENT_MIRRORS) {
    installSingleFile(targetDir, mirrorRel, agentsBuf, 0o644, timestamp, stats);
  }

  process.stdout.write(
    `Summary (${lang}): ${stats.created} created, ${stats.updated} updated, ${stats.unchanged} unchanged.\n`
  );
  if (lang === "unknown") {
    process.stdout.write("Note: language unknown — resolve TODO(lang) markers in configs/ and ci/workflow.yml.\n");
  }
  process.stdout.write("Next: read AGENTS.md, run ./scripts/verify.sh, and commit.\n");
}
