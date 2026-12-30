#!/usr/bin/env bash
# Tests tree-tested.yml: runs the real `lookup` step script with a fake `gh`
# that answers the GitHub API from fixed JSON per scenario (no network), and
# checks the tested output and that the script never fails.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

script="$work/lookup.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        id: lookup\n", 1)[1].split("        run: |\n", 1)[1]
lines = []
for l in body.split("\n"):
    if l.strip() and not l.startswith("          "):
        break
    lines.append(l[10:])
print("\n".join(lines))' "$repo_root/.github/workflows/tree-tested.yml" > "$script"

# Fake gh: `gh api <path> --jq <expr>`; answers by path and $SCENARIO, then
# applies the expression with jq (gh uses gojq; both support env.NAME).
mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'GH'
#!/usr/bin/env bash
path=$2 expr=${4:-.}
s=${SCENARIO:-match}
json=""
case "$path" in
  repos/o/r/commits/PRMERGE)
    json='{"commit":{"tree":{"sha":"T1"}},"parents":[{"sha":"B"},{"sha":"H"}]}' ;;
  repos/o/r/commits/MERGE)
    [ "$s" = api-error ] && { echo "HTTP 502" >&2; exit 1; }
    if [ "$s" = two-parents ]; then json='{"commit":{"tree":{"sha":"T1"}},"parents":[{"sha":"P"},{"sha":"H"}]}'
    else json='{"commit":{"tree":{"sha":"T1"}},"parents":[{"sha":"P"}]}'; fi ;;
  repos/o/r/commits/MERGE/pulls)
    if [ "$s" = no-pr ]; then json='[{"number":3,"merged_at":null,"merge_commit_sha":"OTHER","head":{"sha":"X"}}]'
    else json='[{"number":7,"merged_at":"2026-12-13T00:00:00Z","merge_commit_sha":"MERGE","head":{"sha":"H"}}]'; fi ;;
  "repos/o/r/actions/workflows/ci.yml/runs?event=pull_request&status=success&head_sha=H&per_page=20")
    if [ "$s" = no-run ]; then json='{"workflow_runs":[]}'; else json='{"workflow_runs":[{"id":101}]}'; fi ;;
  "repos/o/r/actions/runs/101/jobs?per_page=100")
    if [ "$s" = skipped-job ]; then t=skipped; else t=success; fi
    json='{"jobs":[{"id":201,"conclusion":"success","name":"tree / tree"},{"id":202,"conclusion":"'$t'","name":"test"}]}' ;;
  repos/o/r/check-runs/201/annotations)
    if [ "$s" = other-tree ]; then t=T9; else t=T1; fi
    json='[{"title":"other","message":"x"},{"title":"tree-tested","message":"tree='$t'"}]' ;;
  *) echo "fake gh: unexpected path $path" >&2; exit 1 ;;
esac
jq -r "$expr" <<< "$json"
GH
chmod +x "$work/bin/gh"

fail=0
run_case() { # name scenario event sha ref expected
  local name=$1 scenario=$2 event=$3 sha=$4 ref=$5 expected=$6 out code=0 got
  : > "$work/out"
  out=$(PATH="$work/bin:$PATH" GITHUB_OUTPUT="$work/out" SCENARIO=$scenario EVENT_NAME=$event \
    REPO=o/r SHA=$sha REF=$ref DEFAULT_BRANCH=main WORKFLOW_REF="o/r/.github/workflows/ci.yml@$ref" \
    bash "$script" 2>&1) || code=$?
  got=$(sed -n 's/^tested=//p' "$work/out")
  if [ "$code" -ne 0 ]; then got="error (exit $code)"; fi
  if [ "$got" = "$expected" ]; then echo "ok   $name: tested=$got"
  else echo "FAIL $name: expected $expected, got $got"; while IFS= read -r l; do echo "     $l"; done <<< "$out"; fail=1; fi
  if [ "$scenario" = record ] && ! grep -q '^::notice title=tree-tested::tree=T1$' <<< "$out"; then
    echo "FAIL $name: no tree-tested notice"; fail=1
  fi
}

run_case "pull request records its tree"           record      pull_request      PRMERGE refs/pull/7/merge false
run_case "push to main, tree passed in the PR"       match       push              MERGE   refs/heads/main   true
run_case "push to another branch"                    match       push              MERGE   refs/heads/other  false
run_case "other event"                               match       workflow_dispatch MERGE   refs/heads/main   false
run_case "merge commit with two parents"             two-parents push              MERGE   refs/heads/main   false
run_case "no merged PR for the commit"               no-pr       push              MERGE   refs/heads/main   false
run_case "no successful PR run on the final head"    no-run      push              MERGE   refs/heads/main   false
run_case "PR run with a skipped job does not count"  skipped-job push              MERGE   refs/heads/main   false
run_case "PR run recorded a different tree"          other-tree  push              MERGE   refs/heads/main   false
run_case "API error never fails the job"             api-error   push              MERGE   refs/heads/main   false

exit "$fail"
