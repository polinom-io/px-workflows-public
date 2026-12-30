#!/usr/bin/env bash
# Checks that every shared workflow that skips release-please pull requests uses
# the same condition, so a change in one place cannot weaken it in another.
# The condition needs all three: the release-please branch prefix, a GitHub App
# as the PR author and a GitHub App as the sender of the event (a human push or
# edit runs every check). gate.yml accepts the skips under the same condition.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../scripts/require-bash.sh"

cd "$(dirname "$0")/../.."
condition="startsWith(github.head_ref, 'release-please--') && github.event.pull_request.user.type == 'Bot' && github.event.sender.type == 'Bot'"
skipping=(ci-node ci-flutter docs-numbering gitignore-check ios-signing-check lockfiles-check mermaid-check pr-standard repo-checks security)
fail=0

check() {
  if grep -qF -- "$2" "$3"; then
    echo "ok   $1"
  else
    echo "::error file=$3::$1: missing $2"
    fail=1
  fi
}

for name in "${skipping[@]}"; do
  file=".github/workflows/$name.yml"
  check "$name: skip-release-pr input" "      skip-release-pr:" "$file"
  check "$name: job skips on the release PR condition" "!(inputs.skip-release-pr && $condition)" "$file"
done
check "gate: skip-release-pr input" "      skip-release-pr:" .github/workflows/gate.yml
check "gate: accepts skips on the same condition" "$condition" .github/workflows/gate.yml
check "security-check: live assert uses the same condition" "$condition" .github/workflows/security-check.yml

exit "$fail"
