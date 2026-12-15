# Dashboard announcement and login promo

Two places in the dashboard can announce a feature. Draft the copy and the rule for who sees it;
the coder adds them in separate pull requests to ext-theme and readthedocs.org.

## Dashboard announcement (Medium and Large)

A dismissable card in the sidebar of the projects dashboard.

- The card is a template in ext-theme, `readthedocsext/theme/templates/projects/partials/announcements/<name>.html`.
  Copy the structure of `pull-request-previews.html`: a header linking to the docs, a description and a button.
  `ProjectAnnouncementView('<name>')` remembers in the browser that the user closed it.
- `ProjectDashboard.get_context_data()` in readthedocs.org, `readthedocs/projects/views/private.py`,
  picks the template. Only the first matching branch shows, so say where the new one goes in that order.

Draft:

- A header of at most 6 words, linking to the docs page.
- A description of at most 2 sentences, about what the user gets.
- The button text, starting with a verb: "Learn about …", "Try …".
- Who sees it, as a condition the coder can check: every user, Business users only when the feature is only on Business,
  or users who don't use the feature yet ("no project has a pull request preview").
  Prefer the last kind: it stops showing once the user adopts the feature.

## Login promo (Large only)

For the biggest launches, a feature card under the login form, like direct upload's.

- `readthedocsext/theme/templates/account/partials/login_promo.html` in ext-theme holds one branch per promo,
  and `account/login.html` picks one at random with `{% random_choice … %}`.
- A new feature gets the "New feature" ribbon and a "Beta" label if it's in beta.

Draft:

- The feature name, and a sub header of one sentence.
- The button text and the docs link.
- The analytics event name, `login-promo-<name>`.
- Which existing promo it replaces, if any, so the random choice stays at three.
