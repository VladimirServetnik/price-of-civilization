#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

required_files=(
  "AGENTS.md"
  "PROJECT_START.md"
  "BUILD.md"
  "HANDOFF.md"
  "DESIGN.md"
  "docs/UX_AUDIT.md"
  "original/price_of_civilization.html"
  "index.html"
  "prototypes/variant-a-archive.html"
  "prototypes/variant-b-switchboard.html"
  "prototypes/variant-c-swiss.html"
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

validate_html_js() {
  local file="$1"
  node -e '
  const fs = require("fs");
  const file = process.argv[1];
  const outJs = process.argv[2];
  const html = fs.readFileSync(file, "utf8");
  const scripts = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g)];
  if (scripts.length === 0) {
    console.error(`[FAIL] No inline <script> found in ${file}`);
    process.exit(1);
  }
  const combined = scripts.map(m => m[1]).join("\n;\n");
  fs.writeFileSync(outJs, combined, "utf8");

  const flawIds = ["caries", "fomo", "slavery", "zoonosis", "work", "monoculture"];
  for (const id of flawIds) {
    if (!combined.includes(`"${id}"`) && !combined.includes(`\x27${id}\x27`)) {
      console.error(`[FAIL] Missing flaw ID ${id} in ${file}`);
      process.exit(1);
    }
  }

  const phenMatches = combined.match(/\bid:\s*(?:[1-9]|1\d|2[0-4])\b/g) || [];
  const uniquePhenIds = new Set(phenMatches.map(s => s.replace(/\D+/g, "")));
  if (uniquePhenIds.size !== 24) {
    console.error(`[FAIL] Expected 24 phenomenon IDs (1..24) in ${file}, found ${uniquePhenIds.size}`);
    process.exit(1);
  }
  ' "$file" "$TMP_JS"
  node --check "$TMP_JS"
}

validate_html_js "index.html"
node -e '
const fs = require("fs");
const html = fs.readFileSync("index.html", "utf8");
const origHtml = fs.readFileSync("original/price_of_civilization.html", "utf8");

if (html.includes("cdn.tailwindcss.com")) throw new Error("Forbidden Tailwind CDN in index.html");
if (html.includes("execCommand")) throw new Error("Forbidden execCommand in index.html");
if (/(\.innerHTML\s*[+=]|\.outerHTML\s*=|insertAdjacentHTML\s*\()/.test(html)) {
  throw new Error("Forbidden innerHTML/outerHTML/insertAdjacentHTML in index.html");
}
if (!html.includes("closedby=\"any\"")) throw new Error("Missing <dialog closedby=\"any\"> in index.html");
if (!html.includes("prefers-reduced-motion")) throw new Error("Missing prefers-reduced-motion in index.html");
if (!html.includes("id=\"hoverCard\"")) throw new Error("Missing top-left #hoverCard in index.html");
if (!html.includes("[3, 4, 5, 6, 5, 4, 3]")) throw new Error("Missing 30-hex 3-4-5-6-5-4-3 layout in index.html");
if (!html.includes("fisherYates")) throw new Error("Missing Fisher-Yates shuffle in index.html");
if (!html.includes("assets/tiles/")) throw new Error("Missing assets/tiles/ integration in index.html");

const requiredTiles = [
  "flaw-caries", "flaw-fomo", "flaw-slavery", "flaw-zoonosis", "flaw-work", "flaw-monoculture",
  ...Array.from({ length: 24 }, (_, i) => `phen-${i + 1}`)
];
for (const tileId of requiredTiles) {
  const tilePath = `assets/tiles/${tileId}.webp`;
  if (!fs.existsSync(tilePath)) {
    throw new Error(`Missing required tile illustration: ${tilePath}`);
  }
  const st = fs.statSync(tilePath);
  if (st.size < 1024) {
    throw new Error(`Tile illustration too small/corrupt (${st.size}B): ${tilePath}`);
  }
}

function extract(src) {
  const m = src.match(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/);
  if (!m) throw new Error("Missing inline script");
  const ex = m[1].match(/const FLAWS = (\[[\s\S]*?\n\s*\]);[\s\S]*?const PHENOMENA = (\[[\s\S]*?\n\s*\]);/);
  if (!ex) throw new Error("Could not extract FLAWS/PHENOMENA");
  return new Function(`const FLAWS=${ex[1]};const PHENOMENA=${ex[2]};return {FLAWS,PHENOMENA};`)();
}

const orig = extract(origHtml);
const curr = extract(html);
if (curr.FLAWS.length !== 6) throw new Error(`Expected 6 flaws, got ${curr.FLAWS.length}`);
if (curr.PHENOMENA.length !== 24) throw new Error(`Expected 24 phenomena, got ${curr.PHENOMENA.length}`);

const origFlaws = new Map(orig.FLAWS.map(f => [f.id, f]));
for (const f of curr.FLAWS) {
  const of = origFlaws.get(f.id);
  if (!of || of.title !== f.title || of.root !== f.root) {
    throw new Error(`Flaw ${f.id} in index.html drifted from original`);
  }
}
const origPhens = new Map(orig.PHENOMENA.map(p => [p.id, p]));
for (const p of curr.PHENOMENA) {
  const op = origPhens.get(p.id);
  if (!op || op.title !== p.title || op.desc !== p.desc || JSON.stringify(op.deps) !== JSON.stringify(p.deps)) {
    throw new Error(`Phenomenon ${p.id} in index.html drifted from original`);
  }
}
'
echo "[PASS] index.html passed syntax, verbatim parity, 30-hex layout, hover-card, dialog, and invariant checks"

for proto in prototypes/variant-*.html; do
  validate_html_js "$proto"

  node -e '
  const fs = require("fs");
  const file = process.argv[1];
  const html = fs.readFileSync(file, "utf8");
  const origHtml = fs.readFileSync("original/price_of_civilization.html", "utf8");

  if (html.includes("cdn.tailwindcss.com")) {
    console.error(`[FAIL] Forbidden Tailwind CDN found in ${file}`);
    process.exit(1);
  }
  if (html.includes("execCommand")) {
    console.error(`[FAIL] Forbidden document.execCommand found in ${file}`);
    process.exit(1);
  }
  if (/(\.innerHTML\s*[+=]|\.outerHTML\s*=|insertAdjacentHTML\s*\()/.test(html)) {
    console.error(`[FAIL] Forbidden innerHTML/outerHTML/insertAdjacentHTML usage found in ${file}`);
    process.exit(1);
  }
  if (!html.includes("<dialog")) {
    console.error(`[FAIL] Native <dialog> missing in ${file}`);
    process.exit(1);
  }

  function extractArrays(sourceHtml, withGroups) {
    const m = sourceHtml.match(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/);
    if (!m) throw new Error("Missing script");
    const code = m[1];
    const pattern = withGroups
      ? /const FLAWS = (\[[\s\S]*?\n\s*\]);[\s\S]*?const GROUPS = (\[[\s\S]*?\n\s*\]);[\s\S]*?const PHENOMENA = (\[[\s\S]*?\n\s*\]);/
      : /const FLAWS = (\[[\s\S]*?\n\]);[\s\S]*?const PHENOMENA = (\[[\s\S]*?\n\]);/;
    const ex = code.match(pattern);
    if (!ex) throw new Error(`Could not extract FLAWS/PHENOMENA arrays from ${sourceHtml.slice(0, 60)}`);
    if (withGroups) {
      return new Function(`const FLAWS=${ex[1]};const GROUPS=${ex[2]};const PHENOMENA=${ex[3]};return {FLAWS,GROUPS,PHENOMENA};`)();
    }
    return new Function(`const FLAWS=${ex[1]};const PHENOMENA=${ex[2]};return {FLAWS,PHENOMENA};`)();
  }

  const orig = extractArrays(origHtml, false);
  const curr = extractArrays(html, true);

  if (curr.FLAWS.length !== 6) throw new Error(`Expected 6 flaws, got ${curr.FLAWS.length}`);
  if (curr.GROUPS.length !== 4) throw new Error(`Expected 4 groups, got ${curr.GROUPS.length}`);
  if (curr.PHENOMENA.length !== 24) throw new Error(`Expected 24 phenomena, got ${curr.PHENOMENA.length}`);

  const origFlawMap = new Map(orig.FLAWS.map(f => [f.id, f]));
  for (const f of curr.FLAWS) {
    const of = origFlawMap.get(f.id);
    if (!of || of.title !== f.title || of.root !== f.root) {
      throw new Error(`Flaw ${f.id} in ${file} drifted from original/price_of_civilization.html`);
    }
  }

  const origPhenMap = new Map(orig.PHENOMENA.map(p => [p.id, p]));
  for (const p of curr.PHENOMENA) {
    const op = origPhenMap.get(p.id);
    if (!op || op.title !== p.title || op.desc !== p.desc || JSON.stringify(op.deps) !== JSON.stringify(p.deps)) {
      throw new Error(`Phenomenon ${p.id} in ${file} drifted from original/price_of_civilization.html`);
    }
    for (const d of p.deps) {
      if (!origFlawMap.has(d)) throw new Error(`Invalid dep ${d} on phenomenon ${p.id}`);
    }
  }

  for (const g of curr.GROUPS) {
    const count = curr.PHENOMENA.filter(p => p.group === g.id).length;
    if (count !== 6) {
      throw new Error(`Group ${g.id} in ${file} has ${count} items, expected 6`);
    }
  }

  for (const f of curr.FLAWS) {
    const affectedGroups = new Set(curr.PHENOMENA.filter(p => p.deps.includes(f.id)).map(p => p.group));
    if (affectedGroups.size < 2) {
      throw new Error(`Flaw ${f.id} in ${file} only affects ${affectedGroups.size} group(s), expected >= 2`);
    }
  }

  // Verify all 35 required SVG symbols exist
  const requiredSymbols = [
    "flaw-caries", "flaw-fomo", "flaw-slavery", "flaw-zoonosis", "flaw-work", "flaw-monoculture",
    ...Array.from({ length: 24 }, (_, i) => `phen-${i + 1}`),
    "ui-info", "ui-close", "ui-copy", "ui-check", "ui-link"
  ];
  for (const sym of requiredSymbols) {
    if (!html.includes(`id="${sym}"`)) {
      throw new Error(`Missing SVG symbol #${sym} in ${file}`);
    }
  }
  ' "$proto"
  echo "[PASS] $proto passed syntax, verbatim parity, invariant, 4x6, cross-group, and SVG checks"
done

if git rev-parse --verify HEAD >/dev/null 2>&1; then
  if ! git diff --quiet HEAD -- original/price_of_civilization.html || ! git diff --cached --quiet -- original/price_of_civilization.html; then
    echo "[FAIL] Frozen baseline original/price_of_civilization.html was modified" >&2
    exit 1
  fi

  added_lines="$(git diff -U0 HEAD -- . ':!verify.sh' | grep -E '^\+[^+]' || true)"
  if echo "$added_lines" | grep -qE '(\.skip\(|\.only\(|@ts-ignore|eslint-disable|pytest\.mark\.skip|# type: ignore|# noqa)'; then
    echo "[FAIL] Forbidden skip/suppression marker detected in git diff" >&2
    exit 1
  fi

  while IFS= read -r ufile; do
    [[ -z "$ufile" || "$ufile" == "verify.sh" ]] && continue
    if [[ -f "$ufile" ]] && grep -qE '(\.skip\(|\.only\(|@ts-ignore|eslint-disable|pytest\.mark\.skip|# type: ignore|# noqa)' "$ufile"; then
      echo "[FAIL] Forbidden skip/suppression marker detected in untracked file: $ufile" >&2
      exit 1
    fi
  done < <(git ls-files --others --exclude-standard)

  echo "[PASS] Git diff & untracked guard + frozen baseline check passed"
fi

echo "[PASS] All L1 checks passed"
