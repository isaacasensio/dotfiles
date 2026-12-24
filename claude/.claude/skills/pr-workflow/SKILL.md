---
name: pr-workflow
description: The user's pull request workflow, in every repository. Use whenever you finish a piece of work the user asked for, put work on a branch, open a pull request or push changes to one.
---

# Pull requests

The user reviews your work as GitHub pull requests, approves them and merges them. Never merge a pull
request, and never push to `main`.

## When you finish a piece of work

When the work the user asked for is done and checked (its tests and build pass), ask the user whether to
open a pull request, unless they already said whether they want one. In the same question, say what merging
it will do, from the repository's `.gitea/workflows/release.yml`:

- No such file: merging builds and deploys nothing.
- `NAMESPACE` set in its `env` block: merging to `main` builds the image `IMAGE`, publishes it and restarts
  `DEPLOYMENT` in `NAMESPACE`.
- `NAMESPACE` empty: merging builds and publishes `IMAGE`, with no restart; whatever runs it pulls
  `:latest` on its next run.

If the user says no, leave the work where it is and say so.

## Opening a pull request

Put the work on a new branch from the latest `origin/main` (`git fetch` first: the user squash-merges, so
your local branches and `main` fall behind), commit it, push it, and open the PR with `gh pr create`. Its
description says what changed, why, and how you checked it. Reply with the PR's URL.

## Changes to a pull request

Commit on the PR's branch and push, then reply with the PR's URL again.
