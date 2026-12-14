# Website

Only for Large launches. The website is the `readthedocs/website` repo, the same Pelican site as the blog.
The coder makes the change there in a separate pull request, following that repo's AGENTS.md;
draft only the copy and where it goes.

Say which page changes:

- `content/pages/features.html`, the features overview, for any new feature worth listing.
- `content/pages/features/<name>.html` for a new page about a whole product area, like `features/reader.html`.
- `content/pages/pricing.html` when the feature is tied to a plan.
- `content/pages/homepage.html` only for a new product area.

For each page:

- A headline with the user benefit, one sentence under it, three short benefits, and a link to the docs.
- For pricing: which plans get the feature. Never guess; leave `TODO(person)` if the plan isn't in the working context.
- Follow "Website copy" in AGENTS.md.
