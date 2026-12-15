#!/bin/bash
#
# Sync the shared part of this repo's AGENTS.md to allowed RTD sibling repos
# that already have one, then commit and push to main.
#
# AGENTS.md is split by the "BEGIN REPO-SPECIFIC RULES" marker. Everything up
# to and including the marker comes from this repo; everything below it is the
# target repo's own and is kept as is. A target without the marker gets the
# shared part followed by the marker.
#
# Usage:
#   ./sync-agents.sh             # dry run - show what would change
#   ./sync-agents.sh --apply     # actually copy, commit, and push

set -euo pipefail

APPLY=0
if [ "${1:-}" = "--apply" ]; then
    APPLY=1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/AGENTS.md"
if [ -n "${RTDDEV_TMP_PATH:-}" ] && [ -d "$RTDDEV_TMP_PATH" ]; then
    TARGET_ROOT="$RTDDEV_TMP_PATH"
else
    TARGET_ROOT="$(dirname "$SCRIPT_DIR")"
fi
TARGET_REPOS=(
    readthedocs.org
    addons
    ext-theme
    readthedocs-ext
    readthedocs-builder
    readthedocs-ops
    readthedocs-corporate
    readthedocs-corporate-ops
)
MARKER="<!-- BEGIN REPO-SPECIFIC RULES"

if [ ! -f "$SOURCE" ]; then
    echo "❌ Source not found: $SOURCE"
    exit 1
fi

if ! grep -q "^$MARKER" "$SOURCE"; then
    echo "❌ Source has no '$MARKER' line: $SOURCE"
    exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Print the source up to and including the marker, then the target below it.
compose() {
    local target_md="$1"
    awk -v marker="$MARKER" '{ print } index($0, marker) == 1 { exit }' "$SOURCE"
    awk -v marker="$MARKER" 'found { print } index($0, marker) == 1 { found = 1 }' "$target_md"
}

COMMIT_MSG="Sync AGENTS.md from readthedocs/common"

echo "Source: $SOURCE"
echo "Target: $TARGET_ROOT"
echo "Mode:   $([ $APPLY -eq 1 ] && echo APPLY || echo 'dry run (use --apply to push)')"
echo

for name in "${TARGET_REPOS[@]}"; do
    repo="$TARGET_ROOT/$name"
    target_md="$repo/AGENTS.md"
    composed="$WORK/$name.md"

    # Must be a git repo
    if [ ! -d "$repo/.git" ]; then
        echo "⏭  $name: not a git repo, skipping"
        continue
    fi

    if [ ! -f "$target_md" ]; then
        echo "⏭  $name: AGENTS.md not found, skipping"
        continue
    fi

    echo "📦 $name"

    # Working tree must be clean (ignoring untracked) so we don't sweep up unrelated changes
    if ! git -C "$repo" diff --quiet || ! git -C "$repo" diff --cached --quiet; then
        echo "   ⚠️  uncommitted changes, skipping"
        continue
    fi

    # Must be on main; switch there first if the checkout is clean.
    branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD)"
    if [ "$branch" != "main" ]; then
        if [ $APPLY -eq 0 ]; then
            echo "   would checkout main from '$branch'"
        elif git -C "$repo" checkout main; then
            echo "   checked out main from '$branch'"
        else
            echo "   ⚠️  could not checkout main from '$branch', skipping"
            continue
        fi
    fi

    if [ $APPLY -eq 0 ]; then
        compose "$target_md" > "$composed"
        if cmp -s "$composed" "$target_md"; then
            echo "   ✓ already up to date"
            continue
        fi
        if ! grep -q "^$MARKER" "$target_md"; then
            echo "   no marker yet: the whole file would be replaced by the shared part"
        fi
        echo "   would update (diff vs current):"
        diff -u "$target_md" "$composed" | sed 's/^/     /' | head -40 || true
        continue
    fi

    # Pull latest main first, so the repo's own rules are current
    if ! git -C "$repo" pull --ff-only origin main; then
        echo "   ❌ pull failed, skipping"
        continue
    fi

    compose "$target_md" > "$composed"
    if cmp -s "$composed" "$target_md"; then
        echo "   ✓ already up to date"
        continue
    fi
    cp "$composed" "$target_md"

    git -C "$repo" add AGENTS.md
    git -C "$repo" commit -m "$COMMIT_MSG"
    git -C "$repo" push origin main
    echo "   ✅ pushed"
done

echo
echo "Done."
