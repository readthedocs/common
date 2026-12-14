# Email

There are two kinds of email. Draft only the second one.

- **Newsletter**: Buttondown sends the latest blog post to the newsletter every week, on its own.
  Nothing to draft; see "Newsletter" in [blog.md](blog.md).
- **Targeted email**: for Large launches that a specific group must know about,
  such as the owners of projects affected by a deprecation.
  The coder writes the database query and sends it through Django with SendGrid; a person runs it.

For a targeted email, draft:

- Who receives it, as a rule the coder can turn into a query:
  "owners of projects that built with `build.os: ubuntu-20.04` in the last 90 days".
  On Read the Docs Community, Read the Docs for Business, or both.
- Subject: what changes for the reader, under 60 characters.
- First sentence: what the reader has to do, and by when.
- At most 150 words, one call to action, and one link, usually to the blog post.
- For a deprecation or a breaking change: the date, what breaks, and the exact steps to avoid it.
- When it should be sent, relative to the blog post: the same day, and again a week before the deadline if there is one.
