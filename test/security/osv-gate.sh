#!/usr/bin/env bash
# Tests the OSV-Scanner step of security.yml (step id `scan`) against a fake
# scanner that replays synthetic reports from test/fixtures/osv-gate/: which
# vulnerability groups fail (CVSS threshold, malicious-package IDs whatever
# their score, unscored HIGH/CRITICAL advisories), the empty-lockfile check and
# its osv-allow-empty opt-out, and osv-enforce: false. No network, no real
# scanner; needs bash, jq and python3 (to extract the step).
#
# Usage: bash test/security/osv-gate.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
fixtures="$repo_root/test/fixtures/osv-gate"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The scan step's script, extracted by its id so the test runs the real code.
step="$work/scan.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: scan\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/security.yml" > "$step"

# Fake osv-scanner: writes FAKE_REPORT to --output-file, FAKE_LOG to stderr and
# exits with FAKE_CODE.
cat > "$work/osv-scanner" <<'FAKE'
#!/usr/bin/env bash
out=""
while [ $# -gt 0 ]; do
  if [ "$1" = --output-file ]; then out=$2; shift; fi
  shift
done
if [ -n "${FAKE_REPORT:-}" ]; then cp "$FAKE_REPORT" "$out"; fi
printf '%b' "${FAKE_LOG:-}" >&2
exit "${FAKE_CODE:-0}"
FAKE
chmod +x "$work/osv-scanner"

fail=0
# run <name> <expected exit> <expected result> <expected high> [VAR=value ...]
run() {
  local name=$1 want_code=$2 want_result=$3 want_high=$4
  shift 4
  local case_dir="$work/case"
  rm -rf "$case_dir"; mkdir -p "$case_dir/tmp"
  : > "$case_dir/out"; : > "$case_dir/summary"
  local code=0
  (
    cd "$case_dir"
    export RUNNER_TEMP="$case_dir/tmp" GITHUB_OUTPUT="$case_dir/out" GITHUB_STEP_SUMMARY="$case_dir/summary"
    export MIN_CVSS=7 SCAN_PATH=. ENFORCE=true ALLOW_EMPTY="" FAKE_REPORT="" FAKE_LOG="" FAKE_CODE=1
    cp "$work/osv-scanner" "$RUNNER_TEMP/osv-scanner"
    for kv in "$@"; do export "${kv?}"; done
    FAKE_LOG=${FAKE_LOG//@PWD@/$PWD}
    bash "$step"
  ) > "$case_dir/log" 2>&1 || code=$?
  local result high
  result=$(sed -n 's/^result=//p' "$case_dir/out")
  high=$(sed -n 's/^high=//p' "$case_dir/out")
  if [ "$code" = "$want_code" ] && [ "$result" = "$want_result" ] && [ "$high" = "$want_high" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $code result '$result' high '$high'; expected exit $want_code result '$want_result' high '$want_high'"
    sed 's/^/     | /' "$case_dir/log"
    fail=1
  fi
}

f=$fixtures
run "CVSS 9.8 fails at 7"                    1 found 1 FAKE_REPORT="$f/cvss-high.json"
run "CVSS 9.8 passes at 10.1"                0 found 0 FAKE_REPORT="$f/cvss-high.json" MIN_CVSS=10.1
run "CVSS 5.3 is listed, not failed"         0 found 0 FAKE_REPORT="$f/cvss-low.json"
run "malicious, unscored, fails"             1 found 1 FAKE_REPORT="$f/malicious-unscored.json"
run "malicious, CVSS 2.0, fails"             1 found 1 FAKE_REPORT="$f/malicious-scored.json"
run "malicious fails above any threshold"    1 found 1 FAKE_REPORT="$f/malicious-scored.json" MIN_CVSS=10.1
run "unscored HIGH fails"                    1 found 1 FAKE_REPORT="$f/unscored-high.json"
run "unscored critical (lowercase) fails"    1 found 1 FAKE_REPORT="$f/unscored-critical.json"
run "unscored MODERATE is listed"            0 found 0 FAKE_REPORT="$f/unscored-moderate.json"
run "osv-enforce false only warns"           0 found 1 FAKE_REPORT="$f/malicious-unscored.json" ENFORCE=false
run "no vulnerabilities"                     0 none 0 FAKE_CODE=0 FAKE_LOG='Scanned @PWD@/app/pnpm-lock.yaml file and found 396 packages\n'
run "no lockfiles skips"                     0 skipped 0 FAKE_CODE=128 FAKE_LOG='No package sources found, --help for usage information.\n'
run "lockfile with 0 packages fails"         1 empty 0 FAKE_CODE=0 FAKE_LOG='Scanned @PWD@/app/pnpm-lock.yaml file and found 0 packages\n'
run "0 packages fails even with findings"    1 empty 0 FAKE_REPORT="$f/cvss-low.json" FAKE_LOG='Scanned @PWD@/a/package-lock.json file and found 3 packages\nScanned @PWD@/b/pnpm-lock.yaml file and found 0 packages\n'
run "osv-allow-empty glob passes it"         0 none 0 FAKE_CODE=0 FAKE_LOG='Scanned @PWD@/app/pnpm-lock.yaml file and found 0 packages\n' ALLOW_EMPTY=$'other.lock\napp/*.yaml'
run "osv-allow-empty other path still fails" 1 empty 0 FAKE_CODE=0 FAKE_LOG='Scanned @PWD@/app/pnpm-lock.yaml file and found 0 packages\n' ALLOW_EMPTY='web/pnpm-lock.yaml'
run "empty lockfile only warns, no enforce"  0 empty 0 FAKE_CODE=0 FAKE_LOG='Scanned @PWD@/app/pnpm-lock.yaml file and found 0 packages\n' ENFORCE=false
run "scanner error fails"                    2 "" "" FAKE_CODE=2

exit "$fail"
