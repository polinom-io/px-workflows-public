#!/usr/bin/env bash
# The runner prints each step's env in the log, so pr-standard.yml must read the
# PR body from the event file and never through an expression. Checks that, and
# that the `check` step reads the body from the file.
# Usage: event-body.sh [workflow file]
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
workflow="${1:-$repo_root/.github/workflows/pr-standard.yml}"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail=0

# Any expression that expands the body, or an object that contains it.
if grep -nE '\$\{\{[^}]*(pull_request\.body|toJSON\( *github( *\)|\.event( *\)|\.pull_request *\))))' "$workflow"; then
  echo "FAIL  the PR body goes through an expression"; fail=1
else echo "ok    the PR body never goes through an expression"; fi

python3 -I -c '
import sys
body = open(sys.argv[1]).read().split("        id: check\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$workflow" > "$tmp/step.py"

# expect <name> <expected exit> <expected result> <body>
expect() {
  local out actual got
  : > "$tmp/output"; : > "$tmp/summary"
  python3 -I -c 'import json, sys; print(json.dumps({"pull_request": {"body": sys.argv[1] or None}}))' "$4" > "$tmp/event.json"
  out=$(TEST_MODE=false EVENT_NAME=pull_request EVENT_TITLE="fix: handle empty input" EVENT_AUTHOR_TYPE=User \
    GITHUB_EVENT_PATH="$tmp/event.json" GITHUB_OUTPUT="$tmp/output" GITHUB_STEP_SUMMARY="$tmp/summary" \
    python3 -I "$tmp/step.py" 2>&1); actual=$?
  got=$(sed -n 's/^result=//p' "$tmp/output")
  if [ "$actual" = "$2" ] && [ "$got" = "$3" ]; then echo "ok    $1"
  else echo "FAIL  $1 (exit $actual, result '$got'): $out"; fail=1; fi
}
valid=$'## Summary\r\nText.\r\n## Test plan\r\nUnit tests.\r\n## Checklist\r\n- [x] Commits are signed.\r\n- [x] No secrets.\r\n- [x] No real personal data.\r\n- [x] Reusable workflow considered.\r\n- [x] Docs updated.\r\n'
expect "a valid body in the event file passes" 0 pass "$valid"
expect "a null body in the event file fails"   1 fail ""
exit "$fail"
