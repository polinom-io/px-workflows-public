#!/usr/bin/env bash
# Parity between pr-standard.yml and schemas/pr-standard.json, plus a check
# that a deliberate mismatch is caught, then the tests of the identity and
# session-links steps and of how the body reaches the scripts.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
here=$(cd "$(dirname "$0")" && pwd); repo_root=$(cd "$here/../.." && pwd)
fail=0
bash "$here/parity.sh" || fail=1
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
sed 's/"max_length": 72/"max_length": 80/' "$repo_root/schemas/pr-standard.json" > "$tmp/mismatch.json"
if out=$(bash "$here/parity.sh" "$repo_root/.github/workflows/pr-standard.yml" "$tmp/mismatch.json"); then
  echo "FAIL  a changed max_length was not detected"; fail=1
elif grep -q '.title.max_length: workflow=72 file=80' <<<"$out"; then echo "ok    a mismatch is detected and named"
else echo "FAIL  mismatch output unexpected: $out"; fail=1; fi
bash "$here/identity.sh" || fail=1
bash "$here/session-links.sh" || fail=1
bash "$here/event-body.sh" || fail=1
exit "$fail"
