#!/bin/bash
#
# Calculates the next semantic version from the latest v* tag and the
# MARKETING_VERSION in project.yml, using the increment type reported by
# bump-version.sh.
#
# Output: <version> (e.g., 1.2.3)
#

set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd)"

INCREMENT_TYPE=$("${SCRIPT_DIR}/bump-version.sh")

GIT_TAG=$(git describe --tags --match "v*" --abbrev=0 2>/dev/null || echo "v0.0.0")
GIT_TAG="${GIT_TAG#v}"

if [ ! -f project.yml ]; then
  echo "Error: project.yml not found in current directory" >&2
  exit 1
fi

PROJECT_VERSION=$(grep -m1 -E '^[[:space:]]*MARKETING_VERSION:' project.yml | sed 's/.*MARKETING_VERSION: *"\([^"]*\)".*/\1/' | xargs)

LAST_VERSION=$(printf '%s\n%s\n' "$GIT_TAG" "$PROJECT_VERSION" | sort -V | tail -n1)

IFS='.' read -r MAJOR MINOR PATCH <<< "$LAST_VERSION"

MAJOR=${MAJOR:-0}
MINOR=${MINOR:-0}
PATCH=${PATCH:-0}

case $INCREMENT_TYPE in
  major)
    NEW_VERSION="$((MAJOR + 1)).0.0"
    ;;
  minor)
    NEW_VERSION="${MAJOR}.$((MINOR + 1)).0"
    ;;
  patch)
    NEW_VERSION="${MAJOR}.${MINOR}.$((PATCH + 1))"
    ;;
  *)
    echo "Error: Unknown increment type '$INCREMENT_TYPE'" >&2
    exit 1
    ;;
esac

echo "$NEW_VERSION"
