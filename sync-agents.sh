#!/bin/bash
#
# Generate AGENTS.md and sync subagents (agents/*.md, copied to .claude/agents/)
# and skills (skills/<name>/, copied to .claude/skills/<name>/)
# in allowed RTD sibling repos that already have an AGENTS.md,
# then commit and push to each repo's default branch.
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
SKILLS_SOURCE="$SCRIPT_DIR/skills"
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
    sphinx_rtd_theme
)

# Repos whose default branch isn't main.
default_branch() {
    case "$1" in
        sphinx_rtd_theme) echo master ;;
        *) echo main ;;
    esac
}

if [ ! -f "$SOURCE" ]; then
    echo "❌ Source not found: $SOURCE"
    exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

COMMIT_MSG="Sync AGENTS.md, subagents and skills from readthedocs/common"

# Print the shared rules, then the AGENTS.local.md on branch $2 of repo $1, if it has one.
compose() {
    cat "$SOURCE"
    if git -C "$1" cat-file -e "$2:AGENTS.local.md" 2>/dev/null; then
        echo
        git -C "$1" show "$2:AGENTS.local.md"
    fi
}

# True when skill directory $3 from common matches .claude/skills/<name>/
# on branch $2 of repo $1, with no extra files there.
skill_in_sync() {
    local name rel files
    name="$(basename "$3")"
    files="$(cd "$3" && find . -type f | sed 's|^\./||' | sort)"
    [ "$files" = "$(git -C "$1" ls-tree -r --name-only "$2" -- ".claude/skills/$name/" 2>/dev/null \
        | sed "s|^\.claude/skills/$name/||" | sort)" ] || return 1
    while IFS= read -r rel; do
        git -C "$1" show "$2:.claude/skills/$name/$rel" | cmp -s "$3/$rel" - || return 1
    done <<< "$files"
}

# True when the generated AGENTS.md ($3) and every subagent and skill from common
# match the copies on branch $2 of repo $1, whatever branch is checked out.
# Subagents and skills a repo defines on its own are left alone.
in_sync() {
    git -C "$1" show "$2:AGENTS.md" 2>/dev/null | cmp -s "$3" - || return 1
    for agent in "$AGENTS_SOURCE"/*.md; do
        git -C "$1" show "$2:.claude/agents/$(basename "$agent")" 2>/dev/null \
            | cmp -s "$agent" - || return 1
    done
    for skill in "$SKILLS_SOURCE"/*/; do
        skill_in_sync "$1" "$2" "${skill%/}" || return 1
    done
}

echo "Source: $SOURCE"
echo "Target: $TARGET_ROOT"
echo "Mode:   $([ $APPLY -eq 1 ] && echo APPLY || echo 'dry run (use --apply to push)')"
echo

for name in "${TARGET_REPOS[@]}"; do
    repo="$TARGET_ROOT/$name"
    target_md="$repo/AGENTS.md"

    # Must be a git repo
    if [ ! -d "$repo/.git" ]; then
        echo "⏭  $name: not a git repo, skipping"
        continue
    fi

    # Compare against the remote default branch, not a possibly stale local one.
    # Fetching is read-only, so the dry run does it too.
    base="$(default_branch "$name")"
    remote="origin/$base"
    if ! git -C "$repo" fetch -q origin "$base"; then
        echo "⏭  $name: could not fetch $base, skipping"
        continue
    fi

    # Only repos whose default branch already has an AGENTS.md
    if ! git -C "$repo" cat-file -e "$remote:AGENTS.md" 2>/dev/null; then
        echo "⏭  $name: AGENTS.md not found on $base, skipping"
        continue
    fi

    echo "📦 $name"

    # Working tree must be clean (ignoring untracked) so we don't sweep up unrelated changes
    if ! git -C "$repo" diff --quiet || ! git -C "$repo" diff --cached --quiet; then
        echo "   ⚠️  uncommitted changes, skipping"
        continue
    fi

    # Must be on the default branch; switch there first if the checkout is clean.
    branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD)"
    if [ "$branch" != "$base" ]; then
        if [ $APPLY -eq 0 ]; then
            echo "   would checkout $base from '$branch'"
        elif git -C "$repo" checkout "$base"; then
            echo "   checked out $base from '$branch'"
        else
            echo "   ⚠️  could not checkout $base from '$branch', skipping"
            continue
        fi
    fi

    # Identical? nothing to do
    composed="$WORK/$name.md"
    compose "$repo" "$remote" > "$composed"
    if in_sync "$repo" "$remote" "$composed"; then
        echo "   ✓ already up to date"
        continue
    fi

    if [ $APPLY -eq 0 ]; then
        if ! git -C "$repo" cat-file -e "$remote:AGENTS.local.md" 2>/dev/null; then
            echo "   no AGENTS.local.md: only the shared rules"
        fi
        echo "   would update (diff vs current):"
        diff -u --label "$base:AGENTS.md" --label "generated:AGENTS.md" \
            <(git -C "$repo" show "$remote:AGENTS.md") "$composed" | sed 's/^/     /' | head -40 || true
        for agent in "$AGENTS_SOURCE"/*.md; do
            target_agent="$remote:.claude/agents/$(basename "$agent")"
            if ! git -C "$repo" cat-file -e "$target_agent" 2>/dev/null; then
                echo "     would add .claude/agents/$(basename "$agent")"
            elif ! git -C "$repo" show "$target_agent" | cmp -s "$agent" -; then
                echo "     would update .claude/agents/$(basename "$agent")"
            fi
        done
        for skill in "$SKILLS_SOURCE"/*/; do
            if ! git -C "$repo" cat-file -e "$remote:.claude/skills/$(basename "$skill")" 2>/dev/null; then
                echo "     would add .claude/skills/$(basename "$skill")/"
            elif ! skill_in_sync "$repo" "$remote" "${skill%/}"; then
                echo "     would update .claude/skills/$(basename "$skill")/"
            fi
        done
        continue
    fi

    # Never push someone's own unpushed commits along with the sync
    if [ "$(git -C "$repo" rev-list --count "$remote..$base")" -ne 0 ]; then
        echo "   ⚠️  $base has local commits that aren't on $remote, skipping"
        continue
    fi

    # Bring the local default branch up to date first
    if ! git -C "$repo" merge -q --ff-only "$remote"; then
        echo "   ❌ could not fast-forward $base to $remote, skipping"
        continue
    fi

    cp "$composed" "$target_md"
    mkdir -p "$repo/.claude/agents"
    cp "$AGENTS_SOURCE"/*.md "$repo/.claude/agents/"
    # Replace each shared skill as a whole, so files removed in common go away too.
    for skill in "$SKILLS_SOURCE"/*/; do
        target_skill="$repo/.claude/skills/$(basename "$skill")"
        rm -rf "$target_skill"
        mkdir -p "$(dirname "$target_skill")"
        cp -R "$skill" "$target_skill"
    done
    git -C "$repo" add -A AGENTS.md .claude/agents .claude/skills

    if git -C "$repo" diff --cached --quiet -- AGENTS.md .claude/agents .claude/skills; then
        echo "   ✓ no change after update"
        continue
    fi

    if ! git -C "$repo" commit -m "$COMMIT_MSG"; then
        echo "   ❌ commit failed; the changes are left staged in $repo, fix them by hand"
        continue
    fi
    if ! git -C "$repo" push origin "$base"; then
        # Drop the local sync commit so the next run starts again from $remote
        git -C "$repo" reset -q --hard "$remote"
        echo "   ❌ push failed; the sync commit was undone, rerun to try again"
        continue
    fi
    echo "   ✅ pushed"
done

echo
echo "Done."
