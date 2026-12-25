#!/bin/sh
# Bump the project version. VERSION is the single source of truth — cyrius.cyml
# reads it via ${file:VERSION}. Also keeps the daimon registration version string
# (src/daimon.cyr) in sync.
#
# Usage: ./scripts/version-bump.sh 2.1.0
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <version>"
    echo "Current: $(cat VERSION 2>/dev/null)"
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DAIMON="$REPO_ROOT/src/daimon.cyr"
NEW="$1"
OLD=$(tr -d '[:space:]' < "$REPO_ROOT/VERSION")

# The daimon registration holds the version as a literal, which must match VERSION. Look
# for it before writing anything: a bump that stopped half way would leave the two apart,
# and the next run would find VERSION done.
if ! grep -qF "_registration_new(\"varna\", \"$OLD\"," "$DAIMON"; then
    echo "error: $DAIMON does not register varna at $OLD, the version in VERSION; nothing was changed" >&2
    exit 1
fi

if [ "$NEW" = "$OLD" ]; then
    echo "Already at $OLD"
    exit 0
fi

sed -i "s|_registration_new(\"varna\", \"$OLD\",|_registration_new(\"varna\", \"$NEW\",|" "$DAIMON"
echo "$NEW" > "$REPO_ROOT/VERSION"

echo "Bumped $OLD -> $NEW (cyrius.cyml tracks VERSION via \${file:VERSION})."
echo "Add a CHANGELOG entry, then tag and push."
