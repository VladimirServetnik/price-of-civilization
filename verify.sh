#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

required_files=(
  "AGENTS.md"
  "PROJECT_START.md"
  "BUILD.md"
  "HANDOFF.md"
  "docs/UX_AUDIT.md"
  "original/price_of_civilization.html"
  "index.html"
)

for f in "${required_files[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "[FAIL] Missing required file: $f" >&2
    exit 1
  fi
done
echo "[PASS] Required project files present"

TMP_JS="$(mktemp /tmp/civprice_verify_XXXXXX.js)"
trap 'rm -f "$TMP_JS"' EXIT

node -e '
const fs = require("fs");
const html = fs.readFileSync("index.html", "utf8");
const scripts = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g)];
if (scripts.length === 0) {
  console.error("[FAIL] No inline <script> found in index.html");
  process.exit(1);
}
const combined = scripts.map(m => m[1]).join("\n;\n");
fs.writeFileSync(process.argv[1], combined, "utf8");

const flawIds = ["caries", "fomo", "slavery", "zoonosis", "work", "monoculture"];
for (const id of flawIds) {
  if (!combined.includes(`"${id}"`) && !combined.includes(`\x27${id}\x27`)) {
    console.error(`[FAIL] Missing flaw ID in index.html: ${id}`);
    process.exit(1);
  }
}

const phenMatches = combined.match(/\bid:\s*(?:[1-9]|1\d|2[0-4])\b/g) || [];
const uniquePhenIds = new Set(phenMatches.map(s => s.replace(/\D+/g, "")));
if (uniquePhenIds.size !== 24) {
  console.error(`[FAIL] Expected 24 phenomenon IDs (1..24), found ${uniquePhenIds.size}`);
  process.exit(1);
}
' "$TMP_JS"

node --check "$TMP_JS"
echo "[PASS] index.html inline JS syntax valid (6 flaws, 24 phenomena)"

if git rev-parse --verify HEAD >/dev/null 2>&1; then
  # Guard frozen baseline
  if ! git diff --quiet HEAD -- original/price_of_civilization.html || ! git diff --cached --quiet -- original/price_of_civilization.html; then
    echo "[FAIL] Frozen baseline original/price_of_civilization.html was modified" >&2
    exit 1
  fi

  # Guard newly added test-skip or suppression markers
  added_lines="$(git diff -U0 HEAD -- . ':!verify.sh' | grep -E '^\+[^+]' || true)"
  if echo "$added_lines" | grep -qE '(\.skip\(|\.only\(|@ts-ignore|eslint-disable|pytest\.mark\.skip|# type: ignore|# noqa)'; then
    echo "[FAIL] Forbidden skip/suppression marker detected in git diff" >&2
    exit 1
  fi
  echo "[PASS] Git diff guard & frozen baseline check passed"
else
  echo "[INFO] No HEAD commit yet; skipping diff guard"
fi

echo "[PASS] All L1 checks passed"
