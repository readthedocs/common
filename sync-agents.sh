#!/bin/bash
#
# Generate AGENTS.md and sync subagents (agents/*.md, copied to .claude/agents/)
# in allowed RTD sibling repos that already have an AGENTS.md,
# then commit and push to main.
#
# Each generated AGENTS.md is this repo's AGENTS.md (the shared rules)
# followed by the target repo's AGENTS.local.md (its own rules), if it has one.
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
AGENTS_SOURCE="$SCRIPT_DIR/agents"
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

if [ ! -f "$SOURCE" ]; then
    echo "❌ Source not found: $SOURCE"
    exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Print the shared rules, then the repo's own rules if it has any.
compose() {
    local local_md="$1/AGENTS.local.md"
    cat "$SOURCE"
    if [ -f "$local_md" ]; then
        echo
        cat "$local_md"
    fi
}

# True when the generated AGENTS.md and every subagent from common match the copies in $1.
# Subagents a repo defines on its own are left alone.
in_sync() {
    cmp -s "$2" "$1/AGENTS.md" || return 1
    for agent in "$AGENTS_SOURCE"/*.md; do
        cmp -s "$agent" "$1/.claude/agents/$(basename "$agent")" || return 1
    done
}

COMMIT_MSG="Sync AGENTS.md and subagents from readthedocs/common"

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
        compose "$repo" > "$composed"
        if in_sync "$repo" "$composed"; then
            echo "   ✓ already up to date"
            continue
        fi
        if [ ! -f "$repo/AGENTS.local.md" ]; then
            echo "   no AGENTS.local.md: only the shared rules"
        fi
        echo "   would update (diff vs current):"
        diff -u "$target_md" "$composed" | sed 's/^/     /' | head -40 || true
        for agent in "$AGENTS_SOURCE"/*.md; do
            target_agent="$repo/.claude/agents/$(basename "$agent")"
            if [ ! -f "$target_agent" ]; then
                echo "     would add .claude/agents/$(basename "$agent")"
            elif ! cmp -s "$agent" "$target_agent"; then
                echo "     would update .claude/agents/$(basename "$agent")"
            fi
        done
        continue
    fi

    # Pull latest main first, so AGENTS.local.md is current
    if ! git -C "$repo" pull --ff-only origin main; then
        echo "   ❌ pull failed, skipping"
        continue
    fi

    compose "$repo" > "$composed"
    if in_sync "$repo" "$composed"; then
        echo "   ✓ already up to date"
        continue
    fi
    cp "$composed" "$target_md"
    mkdir -p "$repo/.claude/agents"
    cp "$AGENTS_SOURCE"/*.md "$repo/.claude/agents/"
    git -C "$repo" add AGENTS.md .claude/agents

    git -C "$repo" commit -m "$COMMIT_MSG"
    git -C "$repo" push origin main
    echo "   ✅ pushed"
done

echo
echo "Done."
