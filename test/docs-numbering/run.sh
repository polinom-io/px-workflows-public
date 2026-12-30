#!/usr/bin/env bash
# Tests docs-numbering.yml: runs the real step script (extracted by its id) on
# synthetic markdown files written to a temp folder.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
step="$tmp/step.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: numbering\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/docs-numbering.yml" > "$step"

docs="$tmp/docs"; mkdir -p "$docs/nested"
fail=0
# expect <name> <expected exit> <expected text in output or ""> <files patterns>
expect() {
  local name="$1" code="$2" text="$3" files="$4" out actual
  out=$(cd "$docs" && FILES="$files" bash "$step" 2>&1); actual=$?
  if [ "$actual" != "$code" ]; then echo "FAIL  $name (expected exit $code, got $actual): $out"; fail=1; return; fi
  if [ -n "$text" ] && ! grep -qF -- "$text" <<<"$out"; then echo "FAIL  $name (output lacks '$text'): $out"; fail=1; return; fi
  echo "ok    $name"
}
file() { printf '%b' "$2" > "$docs/$1"; }
HEAD='---\ntitle: synthetic\n---\n# T\n\n'

file ok.md "${HEAD}## 1. Scope\n\n1.1 One.\n\n1.1.1 Nested.\n\n1.2 Two.\n\n## 3. Gap is allowed\n\n3.1 Three.\n"
expect "ordered sections and rules pass"   0 "Checked 1 file(s); 0 problem(s)." "ok.md"
file zero.md "${HEAD}## 0. About\n\n0.1 One.\n\n0.1.1 Nested.\n\n## 1. Scope\n\n1.1 One.\n"
expect "a first section 0 passes"          0 "Checked 1 file(s); 0 problem(s)." "zero.md"
file dupzero.md "${HEAD}## 0. A\n\n0.1 x\n\n## 0. B\n\n0.2 y\n"
expect "a repeated section 0 fails"        1 "section 0"   "dupzero.md"
file latezero.md "${HEAD}## 1. A\n\n1.1 x\n\n## 0. B\n\n0.1 y\n"
expect "a section 0 after another fails"   1 "section 0"   "latezero.md"
file nosec.md "${HEAD}0.1 x\n\n## 1. A\n\n1.1 y\n"
expect "an item before any section fails"  1 "0.1 is before the first section" "nosec.md"
file zerobullet.md "${HEAD}## 0. A\n\n- a bullet\n"
expect "a bullet in section 0 names 0.k"   1 "number the item as 0.k" "zerobullet.md"
file dupsec.md "${HEAD}## 1. A\n\n1.1 x\n\n## 1. B\n\n1.1 y\n"
expect "a repeated section number fails"   1 "section 1"   "dupsec.md"
file back.md "${HEAD}## 2. A\n\n2.1 x\n\n## 1. B\n\n1.1 y\n"
expect "sections out of order fail"        1 "section 1"   "back.md"
file duprule.md "${HEAD}## 1. A\n\n1.1 x\n\n1.1 y\n"
expect "a repeated rule number fails"      1 "1.1"         "duprule.md"
file wrongsec.md "${HEAD}## 2. A\n\n3.1 x\n"
expect "a rule outside its section fails"  1 "3.1"         "wrongsec.md"
file deep.md "${HEAD}## 1. A\n\n1.1.1.1 too deep\n"
expect "more than three levels fails"      1 "1.1.1.1"     "deep.md"
file bullet.md "${HEAD}## 1. A\n\n- a bullet\n"
expect "a bullet list fails"               1 "bullet"      "bullet.md"
file table.md "${HEAD}## 1. A\n\n| a | b |\n|---|---|\n| 1.1 | x |\n"
expect "table cells are not rules"         0 ""            "table.md"
file fence.md "${HEAD}## 1. A\n\n\`\`\`\n- not a bullet\n\`\`\`\n"
expect "code fences are ignored"           0 ""            "fence.md"
expect "no patterns is a usage error"      64 "no file patterns" ""
expect "a pattern matching nothing fails"  64 "matches no file: missing/*.md" "ok.md
missing/*.md"
cp "$docs/ok.md" "$docs/nested/deep-ok.md"
expect "** matches nested files"           0 "Checked 2 file(s)" "**/*ok.md"
expect "problems in several files add up"  1 "Checked 2 file(s); 2 problem(s)." "bullet.md
deep.md"
exit "$fail"
