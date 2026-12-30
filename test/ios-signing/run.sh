#!/usr/bin/env bash
# Tests ios-signing-check.yml: runs the real step script (extracted by its id) in
# a temporary git repo made from each synthetic fixture under
# test/fixtures/ios-signing/, since the rules read tracked files only.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
fixtures="$repo_root/test/fixtures/ios-signing"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
step="$tmp/step.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: signing\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/ios-signing-check.yml" > "$step"

fail=0
runs=0  # each run gets its own folder, so a case can be run more than once
# expect <case> <allow-committed-team> <expected exit> <expected text or "">
expect() {
  local case="$1" allow="$2" code="$3" text="$4" work out actual
  runs=$((runs + 1)); work="$tmp/$runs-$case-$allow"
  cp -R "$fixtures/$case" "$work"
  git -C "$work" init -q
  git -C "$work" add -A
  : > "$tmp/output"; : > "$tmp/summary"
  out=$(cd "$work" && ALLOW_COMMITTED_TEAM="$allow" GITHUB_OUTPUT="$tmp/output" \
        GITHUB_STEP_SUMMARY="$tmp/summary" bash "$step" 2>&1); actual=$?
  if [ "$actual" != "$code" ]; then echo "FAIL  $case allow=$allow (expected exit $code, got $actual): $out"; fail=1; return; fi
  if [ -n "$text" ] && ! grep -qF -- "$text" <<<"$out"; then echo "FAIL  $case allow=$allow (output lacks '$text'): $out"; fail=1; return; fi
  if grep -qF ABCDE12345 <<<"$out$(cat "$tmp/output" "$tmp/summary")"; then echo "FAIL  $case allow=$allow (a team ID reached the output)"; fail=1; return; fi
  echo "ok    $case allow=$allow"
}
# absent <case> <allow-committed-team> <text the output must not contain>
absent() {
  local case="$1" allow="$2" text="$3" work out
  runs=$((runs + 1)); work="$tmp/$runs-$case-$allow"
  cp -R "$fixtures/$case" "$work"
  git -C "$work" init -q
  git -C "$work" add -A
  out=$(cd "$work" && ALLOW_COMMITTED_TEAM="$allow" GITHUB_OUTPUT=/dev/null \
        GITHUB_STEP_SUMMARY=/dev/null bash "$step" 2>&1)
  if grep -qF -- "$text" <<<"$out"; then echo "FAIL  $case allow=$allow (output has '$text'): $out"; fail=1; return; fi
  echo "ok    $case allow=$allow lacks '$text'"
}

expect flutter-ok      false 0 "1 project file(s) checked"
expect swift-ok        false 0 "1 project file(s) checked"
expect project-team    false 1 "project configuration Debug sets DEVELOPMENT_TEAM"
expect project-team    true  0 "1 project file(s) checked"
expect target-team     false 1 "target App, configuration Release sets DEVELOPMENT_TEAM"
expect target-profile  false 1 "sets PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*]"
expect attributes-team false 1 "TargetAttributes sets DevelopmentTeam"
expect local-tracked   false 1 "ios/Flutter/Signing.local.xcconfig: Signing.local.xcconfig is tracked"
expect local-tracked   true  1 "Signing.local.xcconfig is tracked"
expect committed-team  false 1 "Config/Signing.xcconfig:1: DEVELOPMENT_TEAM has a value"
expect committed-team  true  0 "No tracked .xcodeproj"
expect target-team     true  1 "sets DEVELOPMENT_TEAM"
expect include-chain   false 1 "target App, configuration Release does not reach Signing.xcconfig"
expect include-chain   false 1 "target AppTests, configuration Release does not reach Signing.xcconfig"
absent include-chain   false "configuration Debug does not reach"
absent include-chain   false "target Kit"
expect target-team     false 1 "target App, configuration Debug does not reach Signing.xcconfig"
absent flutter-ok      false "does not reach"
expect xcproj-ok           false 0 "1 project file(s) checked"
absent xcproj-ok           false "does not reach"
expect xcproj-target-team  false 1 "App.xcodeproj/project.xcproj: target App, configuration Release sets DEVELOPMENT_TEAM, PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*] in its build settings"
expect xcproj-target-team  false 1 "target App, configuration Debug sets PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*]"
absent xcproj-target-team  false "configuration Debug sets DEVELOPMENT_TEAM"
expect xcproj-target-team  true  1 "configuration Release sets DEVELOPMENT_TEAM"
expect xcproj-project-team false 1 "project configuration Release sets DEVELOPMENT_TEAM"
absent xcproj-project-team false "PROVISIONING_PROFILE_SPECIFIER"
expect xcproj-project-team true  0 "1 project file(s) checked"
expect xcproj-no-base      false 1 "target App, configuration Release does not reach Signing.xcconfig"
absent xcproj-no-base      false "configuration Debug does not reach"
absent xcproj-no-base      false "target Kit"
expect xcproj-invalid      false 1 "App.xcodeproj/project.xcproj: could not be read"
expect xcodeproj-unknown   false 1 "App.xcodeproj: no tracked project.pbxproj or project.xcproj"
exit "$fail"
