#!/usr/bin/env bash
# Tests repo-checks.yml without a runner:
#   1. each check's script and shell are identical to the ones of its own
#      workflow, which has the full test suite, and so are the shared defaults;
#   2. the `report` step (extracted by its id) turns the step outcomes into the
#      job's result and outputs, for every combination that matters;
#   3. the lint script is the last step, so caller code can't reach another check;
#   4. the `lint-tools` step installs shellcheck only, and only when it is missing.
# repo-checks-test.yml covers what needs a runner: every enabled check runs
# after another one fails.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
workflows="$repo_root/.github/workflows"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

# extract FILE STEP_ID KEY: the step's `run` block, or its one-line KEY (empty if absent).
extract() {
  python3 -I - "$@" <<'PY'
import re
import sys

path, step_id, key = sys.argv[1:]
text = open(path, encoding="utf-8").read()
steps = [s for s in re.split(r"(?m)^      - ", text) if re.search(rf"(?m)^        id: {re.escape(step_id)}$", s)]
if len(steps) != 1:
    sys.exit(f"{path}: {len(steps)} steps with id {step_id}, expected 1")
if key != "run":
    found = re.search(rf"(?m)^        {re.escape(key)}: (.*)$", steps[0])
    print(found[1] if found else "")
    sys.exit()
lines = []
for line in steps[0].split("        run: |\n", 1)[1].split("\n"):
    if line.strip() and not line.startswith("          "):
        break
    lines.append(line[10:])
print("\n".join(lines).rstrip())
PY
}

same() { # name, expected file, actual file
  if [ ! -s "$2" ]; then echo "::error::$1: nothing extracted"; fail=1
  elif diff -u "$2" "$3"; then echo "ok   $1"
  else echo "::error::$1: differs; copy the change to both workflows"; fail=1; fi
}

while read -r name file step own_step; do
  { extract "$workflows/$file" "$step" shell; extract "$workflows/$file" "$step" run; } > "$work/own"
  { extract "$workflows/repo-checks.yml" "$own_step" shell; extract "$workflows/repo-checks.yml" "$own_step" run; } > "$work/copy"
  same "$name: same script and shell as $file" "$work/own" "$work/copy"
done <<'CHECKS'
gitignore gitignore-check.yml check gitignore
numbering docs-numbering.yml numbering numbering
lockfiles lockfiles-check.yml check lockfiles
ios-signing ios-signing-check.yml signing ios-signing
CHECKS

for default in 'gitignore-check.yml|default: "# --- Secrets and sensitive data (never commit) ---"' \
  'gitignore-check.yml|default: gitignore' 'lockfiles-check.yml|default: .lockfiles.json'; do
  for file in "${default%%|*}" repo-checks.yml; do
    if grep -qF -- "${default#*|}" "$workflows/$file"; then echo "ok   $file has ${default#*|}"
    else echo "::error::$file: missing ${default#*|}"; fail=1; fi
  done
done

extract "$workflows/repo-checks.yml" report run > "$work/report.sh"

last_step=$(grep -E '^        id: ' "$workflows/repo-checks.yml" | tail -n 1)
steps_after=$(sed -n '/^        id: lint$/,$p' "$workflows/repo-checks.yml" | grep -c '^      - ' || true)
if [ "$last_step" = "        id: lint" ] && [ "$steps_after" = 0 ]; then echo "ok   the lint script is the last step"
else echo "::error::the lint script must be the last step of repo-checks.yml"; fail=1; fi

# report NAME EXPECTED_EXIT "result gitignore numbering lockfiles ios-signing" ENFORCE
# then enabled:outcome for each check, in that order, and whether lint is on.
report() {
  local name=$1 want_exit=$2 want=$3 enforce=$4 code=0 got
  : > "$work/out"
  GITHUB_OUTPUT="$work/out" GITHUB_STEP_SUMMARY="$work/summary" ENFORCE=$enforce \
    GITIGNORE_ON=${5%%:*} GITIGNORE=${5#*:} NUMBERING_ON=${6%%:*} NUMBERING=${6#*:} \
    LOCKFILES_ON=${7%%:*} LOCKFILES=${7#*:} \
    IOS_SIGNING_ON=${8%%:*} IOS_SIGNING=${8#*:} LINT_ON=$9 \
    bash --noprofile --norc -e "$work/report.sh" > "$work/log" 2>&1 || code=$?
  got=$(for key in result gitignore numbering lockfiles ios-signing; do sed -n "s/^$key=//p" "$work/out"; done | paste -sd' ' -)
  if [ "$code" = "$want_exit" ] && [ "$got" = "$want" ]; then echo "ok   report: $name"
  else echo "::error::report: $name: expected exit $want_exit '$want', got exit $code '$got'"; cat "$work/log"; fail=1; fi
}
on=true:success bad=true:failure off=false:skipped
report "all pass"                       0 "pass pass pass pass pass" true  $on  $on  $on  $on  true
report "one fails"                      1 "fail pass fail pass pass" true  $on  $bad $on  $on  false
report "only ios-signing fails"         1 "fail pass pass pass fail" true  $on  $on  $on  $bad false
report "all fail"                       1 "fail fail fail fail fail" true  $bad $bad $bad $bad true
report "disabled checks are off"        0 "pass off pass off off"    true  $off $on  $off $off false
report "an enabled check that never ran fails" 1 "fail fail pass pass off" true true:skipped $on $on $off false
report "no check enabled fails"         1 "fail off off off off"     true  $off $off $off $off false
report "only lint enabled"              0 "pass off off off off"     true  $off $off $off $off true
report "enforce false only reports"     0 "fail pass fail pass off"  false $on  $bad $on  $off false
extract "$workflows/repo-checks.yml" lint-tools run > "$work/lint-tools.sh"

# Fake tools only on PATH: `sudo` records its arguments and "installs" shellcheck.
mkdir "$work/bin"
ln -s "$(command -v sed)" "$work/bin/sed"
ln -s "$(command -v chmod)" "$work/bin/chmod"
cat > "$work/shellcheck" <<EOF
#!$BASH
echo "version: 0.0.0"
EOF
cat > "$work/bin/sudo" <<EOF
#!$BASH
echo "\$*" >> "$work/sudo.log"
if [ "\$2" = install ]; then echo "\$(<"$work/shellcheck")" > "$work/bin/shellcheck"; chmod +x "$work/bin/shellcheck"; fi
EOF
chmod +x "$work/shellcheck" "$work/bin/sudo"

lint_tools() { # name, expected sudo calls
  local code=0
  : > "$work/sudo.log"
  PATH="$work/bin" "$BASH" --noprofile --norc -eo pipefail "$work/lint-tools.sh" > "$work/log" 2>&1 || code=$?
  if [ "$code" = 0 ] && [ "$(<"$work/sudo.log")" = "$2" ]; then echo "ok   lint-tools: $1"
  else echo "::error::lint-tools: $1: exit $code"; cat "$work/log" "$work/sudo.log"; fail=1; fi
}
lint_tools "installs only shellcheck when missing" \
  $'apt-get update -qq\napt-get install -y -qq --no-install-recommends shellcheck'
lint_tools "installs nothing when shellcheck is there" ""
exit "$fail"
