# Blog post

The blog lives in the `readthedocs/website` repo, a Pelican site.
Each post is `content/posts/<slug>.md`, with the slug made from the title (`direct-upload.md`, `ubuntu-26-04.md`).
Draft the whole file, front matter included, so a person can copy it there as it is.

## Front matter

```
title: <what users get, not a pun>
date: TODO(person): publish date, YYYY-MM-DD
description: <one sentence for the listing and link previews>
category: <Changelog|Feature announcement>
tags: <2 to 4, comma separated, reusing tags from earlier posts>
authors: TODO(person): author's full name
status: published
image: TODO(person): /images/posts/<slug>.jpg
image_credit: TODO(person): credit with links, for Unsplash or other photos
```

Leave one blank line after the front matter.

## Changelog posts (Small, and deprecations)

- 80 to 300 words, no sections unless it's a deprecation.
- First sentence: what's new, or what's going away and when.
- The smallest working example: a `.readthedocs.yaml` snippet, a URL, a setting.
- End with a link to the docs or to support for feedback.
- For a deprecation: the date in bold in the first lines, who is affected (with numbers if the context has them),
  a "Deprecation timeline" list, and "How to update your project" with the exact change.

## Feature announcement posts (Medium and Large)

- 300 to 600 words, with `##` sections such as "How it works", "Why we built this" and "Getting started".
- First paragraph: the problem users had, then what they can do now, with the feature name in bold and linked to the docs.
- "How it works": the smallest working example first, then the options that matter.
- "Why we built this": what users asked for, in one or two paragraphs. Skip how we built it.
- "Getting started": who can use it (Community, Business, beta) and the call to action segment below.
- End by asking for feedback, linking to support.
- Mark every screenshot as `TODO(person): screenshot of …`. The tester's screenshots from the pull request are a good start.

## Call to action

Links into the dashboard go through `/go/?next=<dashboard path>` inside `<readthedocs-platform-chooser>`,
which sends the reader to Read the Docs Community or Business:

```html
<div class="ui raised segment">

  <div class="ui small header">Short title of the action</div>

  <p>
    One sentence about what the button does.
  </p>

  <div class="ui basic fitted segment">
    <div class="ui basic fitted center aligned segment">
      <readthedocs-platform-chooser>
        <a class="ui teal button" href="https://about.readthedocs.com/go/?next=/dashboard/">
          Button text
          <i class="fas fa-external-link icon"></i>
        </a>
      </readthedocs-platform-chooser>
    </div>
  </div>

</div>
```

## Newsletter

Buttondown reads the blog's feed and emails the latest post to the newsletter once a week.
The feed only carries the most recent post, so two posts published in the same week means only the second one is emailed.
If the kit has a post and another launch is close, say so under "Before launch".
