# Voice

Notes from the 15 most recent posts on the blog (readthedocs/website, `content/posts/`, February 2025 to November 2026).
The posts next to this file are full examples:

- [direct-upload.md](direct-upload.md): a Feature announcement.
- [llms-txt-support.md](llms-txt-support.md): a short Changelog post.
- [ubuntu-20-04-deprecated.md](ubuntu-20-04-deprecated.md): a deprecation.

## How the posts sound

- Written as "we", by a named person, to "you". Friendly and plain, never salesy.
- They open with the reader's situation or a direct statement of what's new:
  "Traditionally, hosting your documentation on Read the Docs meant building it on Read the Docs."
  "We now support serving llms.txt files from the root of your documentation domain."
- The feature name goes in bold and links to the docs the first time it appears.
- One idea per line in the Markdown source: lines break at clauses, not at a fixed width.
- Short `##` sections with plain names: "How it works", "Why we built this", "Getting started",
  "What's new", "Is my project affected?", "How to update your project", "Give us feedback".
- Concrete before abstract: a YAML or shell snippet early, then the explanation.
- Honest about limits: betas are called betas, and what doesn't work yet is said plainly
  (for example, pull requests from forks can't upload previews).
- Say who can use it: Read the Docs Community, Read the Docs Business, or both.
- They end with a way to give feedback: a link to support or to open an issue.
- Deprecations give the date in bold early, the number of projects affected, a timeline and the exact change to make.

## Lengths

- Changelog: 80 to 300 words.
- Feature announcement: 200 to 600 words.
- Engineering and Meta posts run longer (1,000 to 2,000 words) and are not launches; the marketing agent doesn't write them.
