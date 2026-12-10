#!/usr/bin/env bash
# Tests the secret scan scope in security.yml on a synthetic repo built here:
# a key-looking token on an unrelated branch must not fail a pull request, a
# token the pull request adds must fail it, and the scheduled run (--all) must
# still find the unrelated one. Tokens are random and generated at run time;
# nothing key-like is committed to this repo.
#
# Usage: SCANNER=/path/to/betterleaks bash test/security/secrets-scope.sh
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
: "${SCANNER:?set SCANNER to the betterleaks binary}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The scan step's script, extracted by its id so the test runs the real code.
scan="$work/scan.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: secrets-scan\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/security.yml" > "$scan"

token() { printf 'ghp_%s' "$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 36)"; }

src="$work/repo"
git init -q -b main "$src"
g() { git -C "$src" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false "$@"; }
echo "hello" > "$src/readme.txt"; g add -A; g commit -qm init
base=$(g rev-parse HEAD)

g switch -qc unrelated
printf 'token = "%s"\n' "$(token)" > "$src/fixture.txt"; g add -A; g commit -qm "unrelated fixture"

g switch -q main; g switch -qc pr-clean
echo "clean change" >> "$src/readme.txt"; g add -A; g commit -qm clean
clean_head=$(g rev-parse HEAD)

g switch -q main; g switch -qc pr-leak
printf 'token = "%s"\n' "$(token)" > "$src/config.txt"; g add -A; g commit -qm leak
leak_head=$(g rev-parse HEAD)

g switch -q main

fail=0
run_case() { # name expected(pass|leak|error) checkout event base head
  local name=$1 expected=$2 ref=$3 event=$4 b=${5:-} h=${6:-} out code=0 got
  g switch -q "$ref"
  out=$(cd "$src" && EVENT_NAME=$event BASE_SHA=$b HEAD_SHA=$h SCANNER=$SCANNER bash "$scan" 2>&1) || code=$?
  if [ "$code" -eq 0 ]; then got=pass
  elif grep -q "leaks found" <<<"$out"; then got=leak
  else got=error; fi
  if [ "$got" = "$expected" ]; then echo "ok   $name ($got)"
  else echo "FAIL $name: expected $expected, got $got (exit $code)"; echo "$out" | sed 's/^/     /'; fail=1; fi
}

run_case "pull request without its own secret ignores the unrelated branch" pass pr-clean pull_request "$base" "$clean_head"
run_case "pull request that adds a secret fails"                            leak pr-leak  pull_request "$base" "$leak_head"
run_case "push to main scans main's history only"                            pass main     push
run_case "scheduled run scans every ref and finds the unrelated branch"      leak main     schedule
run_case "pull request event without SHAs is an error"                       error pr-clean pull_request "" ""

exit "$fail"
