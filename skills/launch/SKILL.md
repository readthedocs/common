---
name: launch
description: Decide how to announce a Read the Docs feature and draft each piece (changelog, dashboard notification, blog post, social posts, email, website). Use when a user-facing change is ready to be announced.
---

# Launching a feature

A launch kit is one Markdown file per feature, `.agents/launch/<feature>.md`,
with the tier, the channels and a draft for each channel.
Nothing in it is published by an agent. A person reviews it, then:

- publishes the blog post, schedules the social posts in Buffer as drafts and sends the email;
- asks the main agent to have the coder add the dashboard notification and the website changes in their repos,
  as ordinary pull requests.

## 1. Pick the tier

Pick the smallest tier that fits, and say why in one sentence.

| Tier   | When                                                                 | Channels                                                    |
|--------|----------------------------------------------------------------------|-------------------------------------------------------------|
| Small  | A fix or improvement users notice but don't need to act on.          | changelog, dashboard                                        |
| Medium | A new feature or option users can start using today.                 | changelog, dashboard, blog, social                          |
| Large  | A new product area, a plan change, or something users must act on.  | changelog, dashboard, blog, social, email, website          |

- Something users must act on (a deprecation, a breaking change, a deadline) is always Large, and the email is required.
- A feature only on Read the Docs for Business goes to Business users only: no Community dashboard notification,
  and the email goes to Business customers.

## 2. Draft each channel

Read the file for each channel in the tier before drafting it:

- [Changelog](channels/changelog.md)
- [Dashboard notification](channels/dashboard.md)
- [Blog post](channels/blog.md)
- [Social posts](channels/social.md)
- [Email](channels/email.md)
- [Website](channels/website.md)

Every channel follows these rules:

- Lead with what the user can do now, not with what we built.
- Direct, second person, no jargon. Follow "Website copy" in AGENTS.md.
- Only claim what the code does today. Check "Known gaps" in the working context.
- Use the marketing names from the public docs. Link to the user docs page for the feature.
- Match the voice of the examples in [examples/](examples/). Copy their tone, not their sentences.
- Leave `TODO(person): …` where a person has to fill something in: a date, a screenshot, a quote, a price.

## 3. Write the launch kit

```markdown
# Launch: <feature name>

Tier: <Small|Medium|Large> — <one sentence why>
Availability: <Community|Business|both>
Docs: <link to the user docs page>
Pull requests: <links>

## Changelog
## Dashboard notification
## Blog post
## Social posts
## Email
## Website

## Before launch
- [ ] <every TODO(person) above, as a checklist>
```

Leave out the sections for channels outside the tier.
