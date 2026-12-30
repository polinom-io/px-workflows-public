#!/usr/bin/env bash
# Tests ci-swift.yml's macOS decision on real git history: runs the `decide`
# step script, extracted by its id, in temporary repos checked out the way the
# gate job does (depth 2). ci-swift-check.yml covers the same step through
# workflow calls in test-mode, where the changed files are given.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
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
print("\n".join(lines))' "$repo_root/.github/workflows/ci-swift.yml" > "$script"

origin="$work/origin"
git init -q -b main "$origin"
commit() { # file
  mkdir -p "$origin/$(dirname "$1")"
  echo "$RANDOM" >> "$origin/$1"
  git -C "$origin" add -A
  git -C "$origin" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false commit -q -m "$1"
  git -C "$origin" rev-parse HEAD
}
root=$(commit README.md)
code=$(commit App/main.swift)
docs=$(commit README.md)
docs2=$(commit docs/guide.md)
zero=0000000000000000000000000000000000000000

fail=0
n=0
check() { # name, expected relevant/unit/ui, event, checked-out commit, before, paths
  n=$((n + 1))
  local dir="$work/case$n" got
  git -C "$origin" branch -f "case$n" "$4"
  git clone -q --depth 2 --branch "case$n" "file://$origin" "$dir" 2> /dev/null
  : > "$work/out"
  if (cd "$dir" && env GITHUB_OUTPUT="$work/out" TEST_MODE=false TEST_CHANGED="" TEST_LABELS="" \
    EVENT="$3" BEFORE="$5" PATTERNS="$6" UNIT_TARGET=AppTests UI_TARGET=AppUITests \
    UI_ON_PR=false MACOS_LABEL=macos LABELS_JSON='["macos"]' \
    bash --noprofile --norc -eo pipefail "$script" > "$work/log" 2>&1); then
    got=$(sed -n 's/^[a-z-]*=//p' "$work/out" | paste -sd/ -)
  else
    got="script failed"
  fi
  if [ "$got" = "$2" ]; then echo "ok    $1"
  else echo "FAIL  $1: expected '$2', got '$got'"; cat "$work/log"; fail=1; fi
}

paths=$'App/*\nApp.xcodeproj/*'
check "push that changes code runs macOS"            true/true/true    push              "$code"  "$root" "$paths"
check "push that changes only docs skips macOS"      false/false/false push              "$docs"  "$code" "$paths"
check "push without paths runs macOS"                true/true/true    push              "$docs"  "$code" ""
check "push of several commits runs macOS"           true/true/true    push              "$docs2" "$root" "$paths"
check "push with no previous commit runs macOS"      true/true/true    push              "$docs"  "$zero" "$paths"
check "push of a root commit runs macOS"             true/true/true    push              "$root"  "$zero" "$paths"
check "manual run ignores paths"                     true/true/true    workflow_dispatch "$docs"  ""      "$paths"
check "pull request that changes code runs macOS"    true/true/false   pull_request      "$code"  ""      "$paths"
check "pull request that changes only docs skips it" false/false/false pull_request      "$docs"  ""      "$paths"
check "scheduled run skips macOS"                    false/false/false schedule          "$code"  ""      "$paths"
exit "$fail"
