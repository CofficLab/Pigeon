#!/bin/bash
#
# Analyzes commits since the last v* tag and picks the next semantic
# version increment, following Conventional Commits.
#
# Output: major|minor|patch
#

set -euo pipefail

LAST_TAG=$(git describe --tags --match "v*" --abbrev=0 2>/dev/null || echo "v0.0.0")

SUBJECTS=$(git log ${LAST_TAG}..HEAD --pretty=format:%s 2>/dev/null || echo "")
MESSAGES=$(git log ${LAST_TAG}..HEAD --pretty=format:%B 2>/dev/null || echo "")

if [ -z "$SUBJECTS" ]; then
  echo "patch"
  exit 0
fi

if echo "$MESSAGES" | grep -qE '^BREAKING CHANGE:'; then
  echo "major"
  exit 0
fi

if echo "$SUBJECTS" | grep -qE '^(feat|fix|refactor|perf)(\([^)]*\))?!:'; then
  echo "major"
  exit 0
fi

if echo "$SUBJECTS" | grep -qE '^feat(\([^)]*\))?:'; then
  echo "minor"
  exit 0
fi

echo "patch"
