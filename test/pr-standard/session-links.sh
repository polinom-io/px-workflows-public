#!/usr/bin/env bash
# Tests the `session-links` step of pr-standard.yml: runs the real step script
# (extracted by its id) against synthetic bodies and commit lists, in place of
# the event and the compare API response. Usage: session-links.sh [workflow file]
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
workflow="${1:-$repo_root/.github/workflows/pr-standard.yml}"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
step="$tmp/step.py"
python3 -I -c '
import sys
parts = open(sys.argv[1]).read().split("        id: session-links\n", 1)
if len(parts) < 2:
    sys.exit("FAIL  no step with id session-links")
lines = []
for l in parts[1].split("        run: |\n", 1)[1].split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$workflow" > "$step" || exit 1

secret_part="SYNTHETIC0000"
link="https://claude.ai/code/session_$secret_part"
plain_id="Agent-Session: 00000000-0000-4000-8000-000000000000"
body_error="::error::The PR body has a claude.ai session link"
commit_warning="::warning::Commit bbbbbbb has a claude.ai session link"

# commits <message>...: shas start with aaaaaaa, bbbbbbb, ccccccc
commits() {
  python3 -I -c '
import json, sys
print(json.dumps([{"sha": "abc"[i] * 40, "commit": {"message": m}} for i, m in enumerate(sys.argv[1:])]))' "$@" > "$tmp/commits.json"
}

# write_event <body>: the event file; an empty body is null, as GitHub sends it
write_event() {
  python3 -I -c 'import json, sys; print(json.dumps({"pull_request": {"body": sys.argv[1] or None}}))' "$1" > "$tmp/event.json"
}

fail=0
# expect <name> <expected exit> <expected output value> <private> <author type> <body> [text the log must have]...
expect() {
  local name="$1" code="$2" result="$3" private="$4" author="$5" body="$6" out actual got text
  shift 6
  : > "$tmp/output"; : > "$tmp/summary"
  write_event "$body"
  out=$(REPO_PRIVATE="$private" AUTHOR_TYPE="$author" GITHUB_EVENT_PATH="$tmp/event.json" COMMITS_FILE="$tmp/commits.json" \
    GITHUB_OUTPUT="$tmp/output" GITHUB_STEP_SUMMARY="$tmp/summary" python3 -I "$step" 2>&1); actual=$?
  got=$(sed -n 's/^session-links=//p' "$tmp/output")
  if [ "$actual" != "$code" ]; then echo "FAIL  $name (expected exit $code, got $actual): $out"; fail=1; return; fi
  if [ "$got" != "$result" ]; then echo "FAIL  $name (expected session-links=$result, got '$got'): $out"; fail=1; return; fi
  for text in "$@"; do
    if ! grep -qF -- "$text" <<<"$out"; then echo "FAIL  $name (output lacks '$text'): $out"; fail=1; return; fi
  done
  if [ "$result" = pass ] && grep -qE '::(error|warning)::' <<<"$out"; then echo "FAIL  $name (unexpected annotation): $out"; fail=1; return; fi
  if grep -qi "$secret_part" <<<"$out$(cat "$tmp/summary" "$tmp/output")"; then echo "FAIL  $name (the link was printed)"; fail=1; return; fi
  echo "ok    $name"
}

commits "feat: one" "feat: two"
expect "no links pass"                            0 pass false User "## Summary"
expect "a bare id in Agent-Session passes"        0 pass false User "$plain_id"
expect "a link to the product page passes"        0 pass false User "Generated with https://claude.com/claude-code and https://claude.ai/code"
expect "an empty body passes"                     0 pass false User ""
expect "a link in the body fails"                 1 fail false User "Agent-Session: $link" "$body_error"
expect "a link in Markdown fails"                 1 fail false User "[session]($link)" "$body_error"
expect "a link in an HTML comment fails"          1 fail false User "<!-- $link -->" "$body_error"
expect "a link in any case fails"                 1 fail false User "HTTPS://CLAUDE.AI/code/session_$secret_part" "$body_error"
expect "a link in a private repo passes"          0 pass true  User "$link"
expect "unknown visibility counts as public"      1 fail ""    User "$link" "$body_error"
expect "a link in a bot PR body only warns"       0 warn false Bot  "$link" "::warning::The PR body has a claude.ai session link"

commits "feat: one" "feat: two

Claude-Session: $link" "$plain_id"
expect "a link in a commit only warns"            0 warn false User "$plain_id" "$commit_warning"
expect "links in the body and a commit: both"     1 fail false User "$link" "$body_error" "$commit_warning"
expect "a commit link in a private repo passes"   0 pass true  User ""

printf '{"message": "Not Found"}' > "$tmp/commits.json"
expect "an unreadable commit list only warns"     0 warn false User "" "::warning::Could not read the pull request's commits"
expect "a body link fails with unreadable commits" 1 fail false User "$link" "$body_error"

exit "$fail"
