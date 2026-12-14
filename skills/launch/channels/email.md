# Email

There are two kinds of email. Draft only the second one.

- **Newsletter**: Buttondown sends the latest blog post to the newsletter every week, on its own.
  Nothing to draft; see "Newsletter" in [blog.md](blog.md).
- **Targeted email**: for Large launches that a specific group must know about,
  such as the owners of projects affected by a deprecation.

## Targeted email

Each one lives in the `readthedocs/readthedocs-ext` repo as `scripts/emails/<year>/<slug>/`, with two files:

- `email.md`: the email. You draft it.
- `script.py`: the query and the send, with `contact_users()` from `readthedocs.core.utils.contact`.
  The coder writes it in a separate pull request, starting from the closest earlier script in `scripts/emails/`.
  A person runs it from a Django shell on the production instance: dry run first, then to themselves, then to everyone.
  See `scripts/emails/README.md` for the guide.

Draft `email.md` in this format, so the coder can copy it as it is:

- **First line: the subject**, under 60 characters, with nothing else on the line.
  Start with `[Action required]` when the reader has to change something.
- The rest is Markdown, rendered as a Django template:
  - `{{ production_uri }}` is the dashboard's base URL, and `{% url 'support' %}` the support page:
    `[Contact us]({{ production_uri }}{% url 'support' %})`.
  - Any other variable, like the list of the reader's affected projects, comes from the script's `get_context()`.
    Name the variables you use, and what each holds, in the launch kit, so the coder can provide them.
- First paragraph: what the reader gets or has to do, and by when, with the date in bold.
- Then `###` sections: "What do I need to do?" with the exact change,
  "Are my projects affected?" listing their projects, and a timeline for deprecations.
- End with a link to the blog post, and to support or replying to the email.
- See `ubuntu-20-04-deprecated.md` in [examples/](../examples/) for the matching blog post;
  the email for it is `scripts/emails/2026/deprecate-ubuntu-20.04/email.md` in readthedocs-ext.

Also write in the launch kit, for the coder:

- Who receives it, as a rule the coder can turn into a query:
  "admins of projects that built with `build.os: ubuntu-20.04` in the last 180 days".
- On Read the Docs Community, Read the Docs for Business, or both.
  Community scripts leave out spam projects; Business scripts only include organizations with an active subscription.
- When to send it, relative to the blog post: the same day, and again a week before the deadline if there is one.
