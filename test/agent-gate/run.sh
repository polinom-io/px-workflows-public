#!/usr/bin/env bash
# Tests agent-trigger-gate.yml: runs the real `decide` step script against the
# synthetic events in test/fixtures/agent-gate/, with a fake `gh` that answers
# the collaborator permission API from a fixed table (no network).
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
fixtures="$repo_root/test/fixtures/agent-gate"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

script="$work/decide.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: decide\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/agent-trigger-gate.yml" > "$script"

# Fake gh: `gh api repos/<repo>/collaborators/<user>/permission --jq .permission`.
mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'GH'
#!/usr/bin/env bash
user=$(sed -E 's#.*/collaborators/([^/]+)/permission#\1#' <<<"$2")
case "$user" in
  team-dev|org-owner|outside-collab|private-member) echo write ;;
  team-reader) echo read ;;
  *) echo "HTTP 404" >&2; exit 1 ;;
esac
GH
chmod +x "$work/bin/gh"

fail=0
run_case() { # fixture event expected(true|false|error) [check-permission] [allowed-bots]
  local fx=$1 event=$2 expected=$3 check=${4:-true} bots=${5-dependabot[bot]} out code=0 got
  : > "$work/out"
  out=$(PATH="$work/bin:$PATH" GITHUB_EVENT_PATH="$fixtures/$fx.json" GITHUB_OUTPUT="$work/out" \
    EVENT_NAME=$event REPO=example/repo ALLOWED_BOTS=$bots CHECK_PERMISSION=$check MIN_PERMISSION=write \
    bash "$script" 2>&1) || code=$?
  if [ "$code" -ne 0 ]; then got=error; else got=$(sed -n 's/^trusted=//p' "$work/out"); fi
  if [ "$got" = "$expected" ]; then echo "ok   $fx ($event, check=$check): $got"
  else echo "FAIL $fx ($event, check=$check): expected $expected, got $got"; echo "$out" | sed 's/^/     /'; fail=1; fi
  # An untrusted author must leave exactly one "Ignored:" line.
  if [ "$expected" = false ] && [ "$(grep -c '^Ignored: author=' <<<"$out")" -ne 1 ]; then
    echo "FAIL $fx: expected one 'Ignored:' log line"; fail=1
  fi
}

run_case comment-none         issue_comment       false
run_case comment-contributor  issue_comment       false
run_case comment-private-member issue_comment     true
run_case comment-contributor  issue_comment       false false
run_case comment-member-write issue_comment       true  false
run_case comment-member-write issue_comment       true
run_case comment-member-read  issue_comment       false
run_case comment-member-read  issue_comment       true  false
run_case pr-collaborator      pull_request        true
run_case review-owner         pull_request_review true
run_case pr-bot-allowed       pull_request        true
run_case pr-bot-allowed       pull_request        false true ""
run_case pr-bot-not-allowed   pull_request        false
run_case pr-fake-bot          pull_request        false
run_case issue-no-author      issues              error
run_case comment-none         workflow_dispatch   error

exit "$fail"
