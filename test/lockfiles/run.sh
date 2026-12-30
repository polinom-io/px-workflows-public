#!/usr/bin/env bash
# Tests the script of lockfiles-check.yml (step id `check`): copies the valid fixture, applies one
# change per case and checks the exit code and the expected problem line.
# Needs bash 4+, jq and yq v4 (as on the ubuntu-24.04 runner).
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
fixture="$repo/test/fixtures/lockfiles/valid-monorepo"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
check="$work/lockfiles-check.sh"
yq '.jobs.check.steps[] | select(.id == "check") | .run' "$repo/.github/workflows/lockfiles-check.yml" > "$check"
[ -s "$check" ] || { echo "::error::could not extract the check script"; exit 1; }
unset GITHUB_OUTPUT
export TODAY=2026-12-08
fail=0

# run_case NAME EXPECTED_EXIT EXPECTED_TEXT MUTATION...
run_case() {
  local name=$1 want_exit=$2 want_text=$3; shift 3
  local dir="$work/$name" out code
  cp -R "$fixture" "$dir"
  (cd "$dir" && eval "$*")
  out=$(WORKING_DIRECTORY="$dir" bash "$check" 2>&1); code=$?
  if [ "$code" != "$want_exit" ]; then
    echo "::error::$name: exit $code, expected $want_exit"; echo "$out"; fail=1; return
  fi
  case "$out" in
    *"$want_text"*) echo "ok   $name" ;;
    *) echo "::error::$name: '$want_text' not in output"; echo "$out"; fail=1 ;;
  esac
}

lf() { jq "$1" .lockfiles.json > .tmp.json && mv .tmp.json .lockfiles.json; }
export -f lf

run_case valid 0 "lockfiles: ok" true
run_case no-config 1 ".lockfiles.json: missing" 'rm .lockfiles.json'
run_case not-json 1 "not valid JSON" 'echo "{" > .lockfiles.json'
run_case bad-version 1 "version must be 1" 'lf ".version = 2"'
run_case unknown-key 1 "units[1]: unknown key: lock" 'lf ".units[1].lock = \"x\""'
run_case bad-manager 1 "units[1].manager must be one of" 'lf ".units[1].manager = \"bun\""'
run_case missing-install 1 "units[1].install is required" 'lf "del(.units[1].install)"'
run_case root-outside 1 "units[1].root must be a relative path" 'lf ".units[1].root = \"../x\""'
run_case planned-no-reason 1 "units[4].reason is required" 'lf "del(.units[4].reason)"'
run_case expired 1 "units[4].until 2026-01-31 has passed" 'lf ".units[4].until = \"2026-01-31\""'
run_case not-covered 1 "apps/new/package.json: not covered by any unit" 'mkdir -p apps/new && echo "{}" > apps/new/package.json'
run_case double-covered 1 "packages/ui/package.json: covered by more than one unit" 'lf ".units += [{\"root\": \"packages/ui\", \"manager\": \"npm\", \"install\": \"npm ci\"}]" && echo "{}" > packages/ui/package-lock.json'
run_case missing-lockfile 1 "lockfile apps/mobile-b/pubspec.lock not found" 'rm apps/mobile-b/pubspec.lock'
run_case missing-manifest 1 "manifest apps/gone/package.json not found" 'lf ".units += [{\"root\": \"apps/gone\", \"manager\": \"npm\", \"install\": \"npm ci\"}]"'
run_case no-dependabot-dir 1 "package-ecosystem \"npm\" with directory \"/apps/legacy-admin\"" 'yq -i "del(.updates[1])" .github/dependabot.yml'
run_case directories-glob-miss 1 "package-ecosystem \"pub\" with directory \"/apps/mobile-b\"" 'yq -i ".updates[2].directories = [\"/apps/mobile-a\"]" .github/dependabot.yml'
run_case no-dependabot-file 1 "package-ecosystem \"npm\" with directory \"/\"" 'rm .github/dependabot.yml'
run_case workspace-exclude 1 "packages/ui/package.json: not covered" 'printf "packages:\n  - \"packages/*\"\n  - \"!packages/ui\"\n" > pnpm-workspace.yaml'
run_case ignored-ok 0 "lockfiles: ok" 'mkdir -p examples/other && echo "{}" > examples/other/package.json'
run_case gradle-active-no-lock 1 "lockfile android/**/gradle.lockfile not found" 'lf ".units[4] |= (del(.status, .reason, .until) | .install = \"./gradlew dependencies --write-locks\")" && yq -i ".updates += [{\"package-ecosystem\": \"gradle\", \"directory\": \"/android\"}]" .github/dependabot.yml'
run_case gradle-active-ok 0 "lockfiles: ok" 'lf ".units[4] |= (del(.status, .reason, .until) | .install = \"./gradlew dependencies --write-locks\")" && yq -i ".updates += [{\"package-ecosystem\": \"gradle\", \"directory\": \"/android\"}]" .github/dependabot.yml && touch android/app/gradle.lockfile'

exit "$fail"
