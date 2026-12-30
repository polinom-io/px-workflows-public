#!/usr/bin/env bash
# Tests scripts/require-bash.sh and that every tracked bash script sources it.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

repo_root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$repo_root"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

while IFS= read -r file; do
  [ "$file" = scripts/require-bash.sh ] && continue
  if grep -q '^\. .*scripts/require-bash\.sh"$' "$file"; then echo "ok   $file sources the guard"
  else echo "::error::$file: does not source scripts/require-bash.sh"; fail=1; fi
done < <(git ls-files '*.sh')

mkdir "$work/scripts"
cp scripts/require-bash.sh "$work/scripts/"
guard() { # name, .bash-version content, expected exit
  local code=0
  echo "$2" > "$work/.bash-version"
  bash -c '. "$1"' _ "$work/scripts/require-bash.sh" 2>/dev/null || code=$?
  if [ "$code" = "$3" ]; then echo "ok   guard: $1"
  else echo "::error::guard: $1: expected exit $3, got $code"; fail=1; fi
}
guard "the repo version passes" "$(cat .bash-version)" 0
guard "a newer bash passes" 4.0 0
guard "an older bash fails" 99.0 2
guard "a bad version file fails" nonsense 2
exit "$fail"
