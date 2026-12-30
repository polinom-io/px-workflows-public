#!/usr/bin/env bash
# Fails when the RULES block inline in pr-standard.yml differs from
# schemas/pr-standard.json (ignoring "$schema"). Usage: parity.sh [workflow] [rules]
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
workflow=${1:-$repo_root/.github/workflows/pr-standard.yml}
rules=${2:-$repo_root/schemas/pr-standard.json}
python3 -I - "$workflow" "$rules" <<'PY'
import json, re, sys
text = open(sys.argv[1]).read()
m = re.search(r'# rules:begin.*?RULES = json\.loads\(r"""\n(.*?)\n\s*"""\)\n\s*# rules:end', text, re.S)
if not m:
    print(f"FAIL  no '# rules:begin ... RULES = json.loads(...) ... # rules:end' block in {sys.argv[1]}")
    sys.exit(1)
inline = json.loads(m.group(1))
published = json.load(open(sys.argv[2]))
published.pop("$schema", None)
if inline == published:
    print("ok    pr-standard.yml rules match schemas/pr-standard.json")
    sys.exit(0)
def diff(a, b, path=""):
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            yield from diff(a.get(k), b.get(k), f"{path}.{k}")
    elif a != b:
        yield f"{path or '.'}: workflow={json.dumps(a)} file={json.dumps(b)}"
print("FAIL  pr-standard.yml rules differ from schemas/pr-standard.json:")
for line in diff(inline, published):
    print("      " + line)
sys.exit(1)
PY
