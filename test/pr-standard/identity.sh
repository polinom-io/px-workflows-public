#!/usr/bin/env bash
# Tests the `identity` step of pr-standard.yml: runs the real step script
# (extracted by its id) against synthetic commit lists, in place of the compare
# API response. Logins are synthetic; the admin one is given only as its sha256.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
step="$tmp/step.py"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: identity\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/pr-standard.yml" > "$step"

admin_hash=$(printf '%s' 'synthetic-admin' | python3 -I -c 'import hashlib,sys; print(hashlib.sha256(sys.stdin.read().encode()).hexdigest())')
other_hash=$(printf '%s' 'someone-else' | python3 -I -c 'import hashlib,sys; print(hashlib.sha256(sys.stdin.read().encode()).hexdigest())')

# commit <sha> <author login|-> <committer login|-> <parent count>
commit() {
  local author="null" committer="null" parents="" i
  [ "$2" != - ] && author="{\"login\": \"$2\"}"
  [ "$3" != - ] && committer="{\"login\": \"$3\"}"
  for ((i = 0; i < $4; i++)); do parents+="${parents:+, }{\"sha\": \"p$i\"}"; done
  printf '{"sha": "%s", "author": %s, "committer": %s, "parents": [%s]}' "$1" "$author" "$committer" "$parents"
}
commits() { local IFS=,; printf '[%s]' "$*" > "$tmp/commits.json"; }

fail=0
# expect <name> <expected exit> <expected identity output> <expected text or ""> <pr author> <admin hashes>
expect() {
  local name="$1" code="$2" result="$3" text="$4" out actual got
  : > "$tmp/output"; : > "$tmp/summary"
  out=$(PR_AUTHOR="$5" ADMIN_LOGIN_SHA256="$6" COMMITS_FILE="$tmp/commits.json" \
    GITHUB_OUTPUT="$tmp/output" GITHUB_STEP_SUMMARY="$tmp/summary" python3 -I "$step" 2>&1); actual=$?
  got=$(sed -n 's/^identity=//p' "$tmp/output")
  if [ "$actual" != "$code" ]; then echo "FAIL  $name (expected exit $code, got $actual): $out"; fail=1; return; fi
  if [ "$got" != "$result" ]; then echo "FAIL  $name (expected identity=$result, got '$got'): $out"; fail=1; return; fi
  if [ -n "$text" ] && ! grep -qF -- "$text" <<<"$out"; then echo "FAIL  $name (output lacks '$text'): $out"; fail=1; return; fi
  if grep -qi 'synthetic-admin' <<<"$out$(cat "$tmp/summary")"; then echo "FAIL  $name (the admin login was printed)"; fail=1; return; fi
  echo "ok    $name"
}

commits "$(commit aaaaaaa1 dev-one dev-one 1)" "$(commit aaaaaaa2 dev-one web-flow 1)"
expect "own commits and a web suggestion pass"      0 pass "" dev-one "$admin_hash"
expect "the PR author as the admin fails"           1 fail "PR author is the shared admin account" synthetic-admin "$admin_hash"
expect "the admin login matches in any case"        1 fail "PR author is the shared admin account" Synthetic-Admin "$admin_hash"
expect "several admin hashes are accepted"          1 fail "PR author is the shared admin account" synthetic-admin "$other_hash, $admin_hash"

commits "$(commit bbbbbbb1 dev-one dev-one 1)" "$(commit bbbbbbb2 synthetic-admin dev-one 1)"
expect "a commit authored by the admin fails"       1 fail "Commit bbbbbbb author is the shared admin account" dev-one "$admin_hash"

commits "$(commit ccccccc1 dev-one synthetic-admin 1)"
expect "a commit committed by the admin fails"      1 fail "Commit ccccccc committer is the shared admin account" dev-one "$admin_hash"

commits "$(commit ddddddd1 dev-one dev-one 1)" "$(commit ddddddd2 dev-one web-flow 2)"
expect "a merge made in the web UI fails"           1 fail "Commit ddddddd is a merge made in the GitHub web UI" dev-one "$admin_hash"
expect "a web merge fails with no admin configured" 1 fail "Commit ddddddd is a merge made in the GitHub web UI" dev-one ""

commits "$(commit eeeeeee1 dev-one dev-one 1)" "$(commit eeeeeee2 dev-one dev-one 2)"
expect "a local merge by the owner passes"          0 pass "" dev-one "$admin_hash"

commits "$(commit fffffff1 - - 1)"
expect "a commit with no linked account passes"     0 pass "" dev-one "$admin_hash"

commits "$(commit 11111111 'app-bot[bot]' web-flow 1)"
expect "a bot PR passes"                            0 pass "" 'app-bot[bot]' "$admin_hash"

commits "$(commit 22222222 synthetic-admin synthetic-admin 1)"
expect "no admin configured skips the admin rule"   0 unconfigured "admin rule skipped" synthetic-admin ""
expect "a malformed admin hash fails"               1 fail "PX_ADMIN_LOGIN_SHA256 is not a list of sha256 hex digests" dev-one "not-a-hash"

printf '{"message": "Not Found"}' > "$tmp/commits.json"
expect "an unreadable commit list fails"            1 fail "could not read the pull request's commits" dev-one "$admin_hash"

exit "$fail"
