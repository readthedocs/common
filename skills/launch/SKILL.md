---
name: launch
description: Decide how to announce a Read the Docs feature and draft each piece (blog post, dashboard announcement, login promo, social posts, email, website). Use when a user-facing change is ready to be announced.
---

# Launching a feature

A launch kit is one Markdown file per feature, `.agents/launch/<feature>.md`,
with the tier, the channels and a draft for each channel.
Nothing in it is published by an agent. A person reviews it, then:

- merges the blog post in the website repo, which also sends it to the newsletter;
- schedules the social posts in Buffer;
- asks the main agent to have the coder add the dashboard announcement, the login promo, the website pages
  and any targeted email, as ordinary pull requests.

## 1. Pick the tier

Pick the smallest tier that fits, and say why in one sentence.

| Tier   | When                                                                | Channels                                                        |
|--------|---------------------------------------------------------------------|-----------------------------------------------------------------|
| Small  | A fix, a new option or a new build image users may want to know about. | Changelog post                                              |
| Medium | A new feature users can start using today.                          | Feature announcement post, dashboard announcement, social posts |
| Large  | A new product area, a plan change, or something users must act on.  | Medium, plus login promo, targeted email and website pages      |

- Something users must act on (a deprecation, a breaking change, a deadline) is always Large,
  and the targeted email goes to the owners of the projects affected. The post goes in the "Changelog" category.
- A feature only on Read the Docs for Business: say so in every piece,
  show the dashboard announcement to Business users only, and leave the Community pricing page alone.

## 2. Draft each channel

Read the file for each channel in the tier before drafting it:

- [Blog post](channels/blog.md), both Changelog and Feature announcement posts
- [Dashboard announcement and login promo](channels/dashboard.md)
- [Social posts](channels/social.md)
- [Email](channels/email.md)
- [Website](channels/website.md)

Every channel follows these rules:

- Lead with what the user can do now, or what they have to do and by when.
- Direct, plain language, no jargon. Follow "Website copy" in AGENTS.md.
- Only claim what the code does today. Check "Known gaps" in the working context.
- Use the marketing names from the public docs, and say whether it's on Read the Docs Community, Read the Docs for Business, or both.
  Link to the user docs page for the feature.
- Match the voice described in [examples/voice.md](examples/voice.md) and the posts next to it. Copy their tone, not their sentences.
- Leave `TODO(person): …` where a person has to fill something in: a date, a screenshot, a header image, a number, a price.

## 3. Write the launch kit

```markdown
# Launch: <feature name>

Tier: <Small|Medium|Large> — <one sentence why>
Availability: <Community|Business|both>
Docs: <link to the user docs page>
Pull requests: <links>

## Blog post
## Dashboard announcement
## Login promo
## Social posts
## Email
## Website

## Before launch
- [ ] <every TODO(person) above, as a checklist>
```

Leave out the sections for channels outside the tier.
