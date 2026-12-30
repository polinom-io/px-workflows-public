#!/usr/bin/env bash
# Validates the agent action log fixtures against schemas/agent-action-log.schema.json:
# test/fixtures/agent-action-log/valid-*.json must pass, invalid-*.json must fail.
# VALIDATE is the check-jsonschema binary (CI installs it from test/lockfiles/uv.lock).
set -u
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
schema="$repo_root/schemas/agent-action-log.schema.json"
dir="$repo_root/test/fixtures/agent-action-log"
validate=${VALIDATE:-check-jsonschema}
fail=0

if "$validate" --check-metaschema "$schema" >/dev/null 2>&1; then echo "ok    schema is valid draft 2020-12"
else echo "FAIL  schema fails its metaschema"; "$validate" --check-metaschema "$schema"; fail=1; fi

count=0
for f in "$dir"/*.json; do
  [ -e "$f" ] || break
  count=$((count + 1))
  name=$(basename "$f")
  if out=$("$validate" --schemafile "$schema" "$f" 2>&1); then got=valid; else got=invalid; fi
  case "$name" in valid-*) want=valid ;; *) want=invalid ;; esac
  if [ "$got" = "$want" ]; then echo "ok    $name ($got)"
  else echo "FAIL  $name: expected $want, got $got"; echo "$out" | sed 's/^/      /'; fail=1; fi
done
if [ "$count" -eq 0 ]; then echo "FAIL  no fixtures found"; fail=1; fi
exit "$fail"
