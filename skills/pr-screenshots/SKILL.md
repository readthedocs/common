---
name: pr-screenshots
description: Publish before/after screenshots of a visual change as an interactive HTML artifact on its GitHub pull request. Use when opening or updating a pull request that changes how something looks (CSS, templates, layout, copy on a page, UI behavior), instead of committing screenshots to the branch.
---

# Screenshots for pull requests with visual changes

When a pull request changes how something looks, put before/after screenshots on it as a **pull request artifact**: one self-contained HTML page with the images embedded, attached to the pull request and its head commit.
Don't commit screenshots to the branch, and don't attach them to the description or a comment.

The page has a side-by-side view and a slider that follows the pointer, and clicking an image shows it at full size.
It uses no JavaScript, because GitHub shows HTML artifacts in a sandbox that doesn't run scripts.

## 1. Take the screenshots

Ask the tester for them, or take them yourself with Playwright.
The repo's `AGENTS.md` names the dev server command and the pages and states worth capturing; follow it.

- Capture **before** on the base branch and **after** on the pull request branch, with the same pages, states, viewport, theme and device scale factor (2x).
  The slider needs both images to have the same dimensions.
  A `git worktree add <tmp>/base origin/main` checkout runs the base alongside the branch.
- Capture each state the change touches: open and closed, light and dark, desktop and mobile, as they apply.
  Skip states the change doesn't affect.
- For something that moves, capture the end state; describe the motion in the pair's note.
- Keep the PNGs in a temporary directory outside the repo, and open each with Read to check it shows what you meant.

## 2. Publish the artifact

`pr_screenshots_artifact.py` sits next to this file. It needs `gh` with a token that can write pull requests (a fine-grained token or a GitHub App token, not a classic one).

```bash
python3 .claude/skills/pr-screenshots/pr_screenshots_artifact.py \
  -o "$TMP/screenshots.html" \
  --title "Flyout: v2 bar" \
  --pair "Flyout closed, desktop=$TMP/before-closed.png,$TMP/after-closed.png|The bar replaces the floating badge" \
  --pair "Flyout open, desktop=$TMP/before-open.png,$TMP/after-open.png" \
  --shot "New search panel=$TMP/after-search.png|Only exists after the change" \
  --publish readthedocs/<repo>#<number> \
  --artifact-name screenshots
```

- `--pair "Label=before,after[|note]"` for anything that exists before and after; `--shot "Label=path[|note]"` for something new.
- Keep the artifact name `screenshots`. Publishing again with the same name adds a new version and links it to the current head commit, so rerun it after each visual change you push.
- The command prints the artifact's URL.
- `--delete` with `--publish` and `--artifact-name` removes an artifact.

## 3. Link it from the description

Right after the summary the author chose, and outside the `<details>` block, add one line:

```markdown
Screenshots: [before/after](https://github.com/readthedocs/<repo>/pull/<number>/artifacts/<n>) (needs the "Pull Request Artifacts" feature preview)
```

Update the description with `gh api -X PATCH repos/readthedocs/<repo>/pulls/<number> -f body=...`, changing only that line.

## 4. Check it

Open the generated HTML locally with Playwright, with JavaScript off, and look at both views.
If a browser signed in to GitHub is available, open the artifact's URL there as well.
