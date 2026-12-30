#!/usr/bin/env bash
# Tests mermaid-check.yml: runs the real step scripts (extracted by their ids) on
# the synthetic files in test/fixtures/mermaid-check/. The render cases need
# tools/mermaid installed (pnpm install --frozen-lockfile --ignore-scripts) and a
# Chrome on PATH, or CHROME_PATH set to a browser binary (for example on macOS).
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
fixtures="$repo_root/test/fixtures/mermaid-check"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
extract() { # extract <step id> <output file>
  python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: " + sys.argv[2] + "\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/mermaid-check.yml" "$1" > "$2"
}
extract blocks "$tmp/blocks.py"
extract render "$tmp/render.sh"
export MMDC="${MMDC:-$repo_root/tools/mermaid/node_modules/.bin/mmdc}"

fail=0
runs=0
# expect <name> <fixture dir> <files patterns> <expected exit> <expected text or ""> [render]
expect() {
  local name="$1" dir="$2" files="$3" code="$4" text="$5" render="${6:-}" out actual
  runs=$((runs + 1)); export BLOCKS_DIR="$tmp/$runs" GITHUB_OUTPUT="$tmp/$runs.out" GITHUB_STEP_SUMMARY=/dev/null
  out=$(cd "$fixtures/$dir" && FILES="$files" python3 -I "$tmp/blocks.py" 2>&1); actual=$?
  if [ -n "$render" ] && [ "$actual" = 0 ]; then
    out+=$'\n'$(cd "$fixtures/$dir" && bash "$tmp/render.sh" 2>&1); actual=$?
  fi
  if [ "$actual" != "$code" ]; then echo "FAIL  $name (expected exit $code, got $actual): $out"; fail=1; return; fi
  if [ -n "$text" ] && ! grep -qF -- "$text" <<<"$out$(cat "$GITHUB_OUTPUT" 2>/dev/null)"; then echo "FAIL  $name (output lacks '$text'): $out"; fail=1; return; fi
  echo "ok    $name"
}

expect "finds backtick and tilde blocks, skips nested examples" ok '**/*.md' 0 "Found 3 Mermaid block(s) in 3 file(s)."
expect "block index points at the diagram's first line"        ok 'diagrams.md' 0 "count=2"
if ! grep -qxF $'0002\tdiagrams.md\t15' "$tmp/2/index.tsv"; then echo "FAIL  index line for the tilde block: $(cat "$tmp/2/index.tsv")"; fail=1; else echo "ok    index line for the tilde block"; fi
expect "a file without blocks gives count 0"                    ok 'plain.md' 0 "count=0"
expect "a pattern matching nothing fails"                       ok $'plain.md\nmissing/*.md' 1 "pattern matches no file: missing/*.md"
expect "no patterns fails"                                      ok '' 1 "no file patterns given"
expect "valid diagrams render"                                  ok '**/*.md' 0 "Rendered 3 Mermaid block(s); 0 failed." render
expect "a broken diagram fails with its file and line"          bad 'broken.md' 1 "::error file=broken.md,line=13::Mermaid block does not render" render
expect "only the broken block fails"                            bad 'broken.md' 1 "Rendered 2 Mermaid block(s); 1 failed." render
exit "$fail"
