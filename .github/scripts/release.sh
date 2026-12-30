#!/usr/bin/env bash
# Tag HEAD as the next v1.x.y and move v1 to it, when action.yml or scripts/ differ from v1.
set -euo pipefail

git fetch --quiet --force --tags origin main
if [[ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]]; then
  echo "main has moved on; its own run will release it."
  exit 0
fi
if git diff --quiet v1 HEAD -- action.yml scripts; then
  echo "action.yml and scripts/ are the same as in v1. Nothing to release."
  exit 0
fi

last="$(git tag --list 'v1.*.*' --sort=-version:refname | head -1)"
[[ "$last" =~ ^v1\.([0-9]+)\.([0-9]+)$ ]] || { echo "unexpected last tag: '$last'" >&2; exit 1; }
next="v1.${BASH_REMATCH[1]}.$((BASH_REMATCH[2] + 1))"

git tag "$next"
git tag --force v1
git push --atomic --force origin "refs/tags/$next" refs/tags/v1
echo "Released $next; v1 now points to $(git rev-parse --short HEAD)."
