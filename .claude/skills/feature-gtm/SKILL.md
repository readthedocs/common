---
name: feature-gtm
description: "Check everywhere a Read the Docs feature must appear to be fully shipped: docs, blog, newsletter, marketing site, pricing, dashboard. Use when launching, announcing or promoting a feature."
---

# Feature go-to-market

A feature is not shipped when the code merges. It is shipped when every place a user or a prospect could learn about it says the same true thing. This skill is the sweep that gets it there.

Use it when asked to launch, announce, promote or "add to the site" a feature, and when asked whether a feature is fully shipped.

## 1. Write the feature brief first

Before touching any page, write down these facts and confirm the ones you can't verify from the code or docs. Every surface below reuses them, and most inconsistencies come from skipping this step.

- **Marketing name.** One name, used everywhere. Not the internal code name.
- **Capability headline.** What it lets someone do, in their words ("Bring your own build"), separate from the feature name ("direct upload").
- **The objection it removes.** Who was blocked before, and why ("we already build our docs in CI").
- **Availability.** Community, Business, or both; which plans; beta or GA; any limit per plan.
- **What stays the same.** The existing benefits the user keeps (versions, previews, search).
- **Evergreen link.** The docs guide. The blog post is a dated link and only belongs in news surfaces.
- **Smallest proof.** A snippet, screenshot or number that shows it working in a few lines.

## 2. Two audiences, two kinds of surface

Decide which audience each surface serves before writing for it.

- **Existing users want news.** Blog post, newsletter, changelog, in-dashboard notices. "New: X" is right here.
- **Prospects want capabilities.** Homepage, features page, tools pages, comparison pages, pricing. Here a feature is described as something the product does, with no "new" framing, because a prospect has no baseline to measure new against.

A news banner on the homepage is the wrong tool: it puts a feature name with no context above the main pitch for the people who know the least. If a banner is still wanted for a short period, add it alongside the capability sections, never instead of them.

## 3. The surface sweep

Go through every row. For each, record one of: updated, already correct, not applicable (with the reason). Do not skip a row silently. Grep each repo for the feature name and for the older capability it changes, since stale claims are as much a gap as missing ones.

### News surfaces

| Surface | Where | Check |
| --- | --- | --- |
| Blog post | `readthedocs/website`, `content/posts/` | Exists, published, links the docs guide |
| Newsletter | Buttondown | Included in the next issue. Never send to the full list without an explicit yes for that send |
| Dashboard blog feed | Reads the blog Atom feed | Appears once the post is published; nothing to edit |
| Changelog | `readthedocs.org` release notes | Entry exists |

### Evergreen surfaces (`readthedocs/website`)

| Surface | Where | Check |
| --- | --- | --- |
| Homepage feature list | `content/pages/homepage.html` | Has an item if the feature answers a common prospect objection |
| Features page | `content/pages/features.html` | Has a real block in the section it belongs to, with the proof snippet |
| Reader features | `content/pages/features/reader.html` | For features readers see |
| Tools pages | `content/pages/tools/` (index and per-tool) | Index card or a line where the feature changes what a tool can do |
| Comparison pages | `content/pages/comparisons/` (one table per competitor) | Row added to every table, placed in the shared or the unique group to match its check marks |
| Pricing | `content/pages/pricing.html` | Plan cards, the compare table, and the "Every plan includes" line all agree with the brief |
| Enterprise | `content/pages/enterprise.html` | If the feature is Enterprise only or changes that pitch |
| Page meta descriptions | `<meta name="description">` on each page | Still match what the page lists |

### Product and docs surfaces

| Surface | Where | Check |
| --- | --- | --- |
| User docs | `readthedocs.org`, `docs/user/` | Guide exists; feature reference pages and the pages for the older way link to it |
| Dashboard discovery | `readthedocs/ext-theme` | A user can find and turn on the feature without reading the blog |
| Business parity | `readthedocs-corporate` | Works and reads correctly there, including slugs, wizard steps and help text |
| Support path | Docs support page, any "contact support to enable" copy | Removed once the feature is self-serve |

This list reflects the surfaces known when the skill was written. If you find another place the feature should appear, do it and add the row.

## 4. Rules for the evergreen pages

- **Give it its own item or block.** Do not fold a mention into an existing item's sentence to save layout work. That reads as an afterthought and hides the feature.
- **Fix the layout properly.** If a new item leaves an orphan row, add another item that the page is genuinely missing, or restructure. Check what the page's meta description promises but the list omits.
- **Match the page's voice.** Read the neighbouring items first. The site's copy is declarative and benefit-led, in second person, with no question hooks and no "Or" lead-ins. Keep the same length as the items beside it.
- **Link the docs guide, not the blog post.**
- **Reuse the existing macros and partials** (`feature_detail_item`, `features.step`, `technical.code_block`, `tool_card`, `comparison.feature_row`, `pricing.feature_row`). No new CSS unless no combination of existing classes works.
- **Check mobile.** Code blocks overflow inside nested grids; measure the block's width at 390px instead of trusting the desktop render.

## 5. Consistency pass

After the edits, read the claims across all pages side by side.

- **Plan availability** says the same thing on pricing cards, the pricing table, the features page and the homepage. A feature shown without a caveat on one page and as a paid tier on another is a bug.
- **One name per feature.** Flag drift such as "Authentication" versus "Documentation authentication" versus "Private documentation".
- **Lists that imply completeness** (for example an SSO provider list on a plan card) are actually complete.
- **Competitor claims** in comparison tables are verified against the competitor's current docs. If you could not verify one, say so in the report.

Report inconsistencies you find in features other than the one being launched, ranked by how likely they are to cost a signup. Do not fix those unasked.

## 6. Deliver

- One PR per repo, as a draft, following that repo's `CLAUDE.md`. Marketing changes go in a single website PR so the claims land together.
- Before and after screenshots for every changed page, at desktop and mobile widths, in the PR and in the reply.
- Finish with a coverage table: each surface from step 3 with its status and a link, then the consistency findings. Anything left as "not applicable" carries its reason, so the reader can disagree.
