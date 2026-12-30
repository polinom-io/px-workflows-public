#!/usr/bin/env bash
# Checks that schemas/lockfiles.schema.json and the jq rules in
# lockfiles-check.yml agree. Each file in test/fixtures/lockfiles/schema/ is
# valid-*.json or invalid-*.json; both validators must give that verdict.
# VALIDATE is the schema validator command (CI pins check-jsonschema); set
# VALIDATE=skip to check the jq side only.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
schema="$repo/schemas/lockfiles.schema.json"
dir="$repo/test/fixtures/lockfiles/schema"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
check="$work/lockfiles-check.sh"
python3 -I -c '
import sys
w = open(sys.argv[1]).read()
body = w.split("        run: |\n", 1)[1]
print("\n".join(l[10:] for l in body.split("\n")))' "$repo/.github/workflows/lockfiles-check.yml" > "$check"
validate=${VALIDATE:-check-jsonschema}
unset GITHUB_OUTPUT
export TODAY=2026-12-08 SCHEMA_ONLY=1
fail=0
count=0

for f in "$dir"/*.json; do
  name=$(basename "$f" .json)
  case "$name" in valid-*) want=valid ;; invalid-*) want=invalid ;; *) echo "::error::$name: name must start with valid- or invalid-"; fail=1; continue ;; esac
  count=$((count + 1))
  if WORKING_DIRECTORY="$dir" CONFIG="$(basename "$f")" bash "$check" >"$work/jq.out" 2>&1; then jq_v=valid; else jq_v=invalid; fi
  if [ "$validate" = skip ]; then schema_v=$want
  elif $validate --schemafile "$schema" "$f" >"$work/schema.out" 2>&1; then schema_v=valid; else schema_v=invalid; fi
  if [ "$jq_v" = "$want" ] && [ "$schema_v" = "$want" ]; then
    echo "ok   $name ($want)"
  else
    echo "::error::$name: expected $want, jq says $jq_v, schema says $schema_v"
    sed 's/^/  jq: /' "$work/jq.out"
    [ "$validate" != skip ] && sed 's/^/  schema: /' "$work/schema.out"
    fail=1
  fi
done
echo "$count fixtures"
exit "$fail"
