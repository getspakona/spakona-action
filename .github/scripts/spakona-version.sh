#!/usr/bin/env bash
# The spakona version the action installs by default lives in action.yml; README.md repeats it.
#   spakona-version.sh get             print the default in action.yml
#   spakona-version.sh latest          print the newest release on PyPI
#   spakona-version.sh set X.Y.Z       write X.Y.Z to action.yml and README.md
#   spakona-version.sh newer A B       succeed when B is a later version than A
set -euo pipefail
cd "$(dirname "$0")/../.."

valid() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "not an X.Y.Z version: '$1'" >&2; exit 1; }; }
get() { sed -n '/^  version:$/,/^  [a-z]/s/^    default: "\(.*\)"$/\1/p' action.yml; }
readme() { sed -n 's/^| `version` | `\([^`]*\)` |.*/\1/p' README.md; }

case "${1:-}" in
  get) version="$(get)"; valid "$version"; echo "$version" ;;
  latest)
    version="$(curl -fsSL --retry 3 https://pypi.org/pypi/spakona/json | python3 -c 'import json, sys; print(json.load(sys.stdin)["info"]["version"])')"
    valid "$version"; echo "$version" ;;
  set)
    valid "${2:-}"
    sed -i "/^  version:\$/,/^  [a-z]/s/^    default: \".*\"\$/    default: \"$2\"/" action.yml
    sed -i "s/^| \`version\` | \`[^\`]*\` |/| \`version\` | \`$2\` |/" README.md
    [[ "$(get)" == "$2" && "$(readme)" == "$2" ]] || { echo "could not write $2 to action.yml and README.md" >&2; exit 1; } ;;
  newer)
    valid "${2:-}"; valid "${3:-}"
    [[ "$2" != "$3" && "$(printf '%s\n' "$2" "$3" | sort -V | tail -1)" == "$3" ]] ;;
  *) echo "usage: $0 get | latest | set X.Y.Z | newer A B" >&2; exit 64 ;;
esac
