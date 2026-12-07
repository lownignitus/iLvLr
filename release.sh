#!/bin/bash
# release.sh: cut a versioned release of iLvLr from master.
# Usage: ./release.sh [version]
#   ./release.sh 3.0.0   releases exactly that version
#   ./release.sh         lets git-cliff pick the next version from the commits
# Adapted from the HopStop setup. The TOC's ## Version line is the only copy of
# the version: the addon reads it in game with C_AddOns.GetAddOnMetadata.

set -e

if [ "$(git branch --show-current)" != "master" ]; then
  echo "Releases are cut from master. Switch to master first." >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree has uncommitted changes. Commit or stash them first." >&2
  exit 1
fi

if [ -n "$1" ]; then
  NEXT="v$1"
else
  NEXT=$(git cliff --bumped-version)
fi
NEXT_CLEAN="${NEXT#v}"

# Stop before touching any file if this version was already released.
if git rev-parse -q --verify "refs/tags/$NEXT" >/dev/null; then
  echo "Tag $NEXT already exists. Pick a new version, or run without one." >&2
  exit 1
fi

sed -i "s/^## Version: .*/## Version: $NEXT_CLEAN/" iLvLr.toc
sed -i "s|^## X-Date: .*|## X-Date: $(date +%Y/%m/%d)|" iLvLr.toc

# History before v2.4.4 predates conventional commits, so the changelog starts there.
git cliff v2.4.4..HEAD --tag "$NEXT" --output CHANGELOG.md

git add CHANGELOG.md iLvLr.toc
git commit -m "chore(release): release $NEXT"
git tag "$NEXT"
git push origin "$NEXT"
git push origin master
echo "Tagged and pushed $NEXT"
