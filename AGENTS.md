# Agents

Notes for AI coding agents (and people) working in this repo.

## Use a worktree for every change

More than one session may be working in this repo at once, and they all
share the main checkout. Edits left there get picked up by whoever commits
next, so never develop in it. Keep it on `main`, clean, and only ever
fast-forward it (`git pull --ff-only`).

Start each change in its own worktree, branched from the latest `main`:

```
git fetch origin
git worktree add ../mc-lan-<branch> -b <branch> origin/main
cd ../mc-lan-<branch>
```

Work, commit and push from there, and open a PR against `main` (it's
protected). Before each commit, check `git status` and `git diff --staged`
show only your own changes.

Once the PR is merged, clean up from the main checkout:

```
git worktree remove ../mc-lan-<branch>
git branch -d <branch>
git pull --ff-only
```

If `main` moves while your PR is open, rebase your branch onto
`origin/main` in your worktree rather than merging `main` into it.
