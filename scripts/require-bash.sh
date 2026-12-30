# shellcheck shell=bash
# Source this right after the `set` line of every bash script (context/engineering/coding-standards.md 3.5).
# It stops the script with exit 2 when the running bash is older than the major.minor in .bash-version;
# a newer one passes. Only bash 3.2 syntax here, so macOS's /bin/bash can read it and print the message.

_px_file="$(dirname "${BASH_SOURCE[0]}")/../.bash-version"
_px_want="$(tr -d '[:space:]' < "$_px_file" 2>/dev/null)" || _px_want=""
case "$_px_want" in
  [0-9]*.[0-9]*) ;;
  *) echo "require-bash: $_px_file must hold a bash major.minor, such as 5.2" >&2; exit 2 ;;
esac
if [ "${BASH_VERSINFO[0]}" -lt "${_px_want%%.*}" ] ||
  { [ "${BASH_VERSINFO[0]}" -eq "${_px_want%%.*}" ] && [ "${BASH_VERSINFO[1]}" -lt "${_px_want#*.}" ]; }; then
  echo "require-bash: this script needs bash $_px_want or newer (found ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}, $BASH). On macOS: brew install bash, with Homebrew's bin folder before /bin in PATH." >&2
  exit 2
fi
unset _px_file _px_want
