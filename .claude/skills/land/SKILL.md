---
name: land
description: Lands the current branch on GitHub. Pushes it, opens a pull request (or reuses the open one), turns on Auto-fix in the desktop app, and turns on GitHub auto-merge so GitHub merges it once CI is green. Also tidies local branches whose pull requests were merged. Use only when the user runs /land.
argument-hint: "[tidy]"
disable-model-invocation: true
---

# Land the current branch

Arguments: $ARGUMENTS

Running `/land` is the user's go-ahead to push **the current branch** for this pull request, including later Auto-fix commits to that same branch. It is not a go-ahead for any other push, such as a push to the default branch, a tag, or another branch.

## 1. Tidy merged branches

Do this first on every run.

1. Run `git fetch --prune`.
2. Find local branches whose upstream is gone (`git branch -vv`, rows marked `: gone]`).
3. Delete each one with `git branch -d` (lowercase, so git refuses anything not merged). If git refuses one, leave it and say so.
4. If you are on one of those branches, switch to the default branch and `git pull --ff-only` before deleting it.

If the argument is `tidy`, report what you deleted and stop here.

## 2. Check the branch

- If you are on the default branch, stop. Say that `/land` needs a feature branch, and offer to create one.
- If there are uncommitted changes, stop and ask whether to commit them. Do not commit on your own.
- If the branch has no commits ahead of the default branch, stop and say there is nothing to land.

## 3. Push and open the pull request

1. Push with `git push -u origin <branch>`.
2. If an open pull request already exists for the branch (`gh pr list --head <branch> --state open`), reuse it.
3. Otherwise, open one with `gh pr create --base <default branch>`, ready for review (never `--draft`).
   - Follow the repo's PR template, if it has one.
   - Write a title that summarizes the change, and a body that covers what changed, why, and what a reviewer should know.
   - End the body with the attribution line from this session's instructions.
4. Give the URL on its own line, wrapped as `<pr-created>URL</pr-created>`.

## 4. Turn on Auto-fix

Only when the desktop app's `ccd_pr` tools are available:

1. Call `get_status`. If it does not show this pull request, call `bind_pr` with its URL.
2. Call `set_monitor` with `auto_fix: true`, `address_comments: true` and the URL.

If the tools are missing, skip this step and say so.

## 5. Turn on auto-merge

First read `gh pr view <number> --json mergeStateStatus`, because `gh pr merge --auto` merges at once when the state is `CLEAN`, `HAS_HOOKS` or `UNSTABLE`:

- `UNKNOWN`: wait a few seconds and read it again.
- `CLEAN`, `HAS_HOOKS` or `UNSTABLE`: run `gh pr checks <number> --required`. Go on only if it lists at least one required check and all of them passed. Otherwise stop, and say that the default branch needs a ruleset that requires the CI check.
- Any other state: go on.

Then run `gh pr merge <number> --auto --merge --delete-branch`.

- If GitHub says auto-merge is not allowed, stop. Say that "Allow auto-merge" is off in the repo settings.
- Never merge directly as a fallback.
- If CI has already passed, GitHub may merge right away. That is fine.

## 6. Report

Say in two or three lines:

- the pull request link;
- that GitHub will merge it once the required checks pass, and will delete the remote branch only if "Automatically delete head branches" is on in the repo settings (`--delete-branch` has no effect on a queued auto-merge);
- that Auto-fix will wake this session if CI fails or a review comment arrives;
- that the next `/land`, or `/land tidy`, removes the local branch once the remote branch is gone.

Do not poll CI or wait for the merge. GitHub and the app's Auto-fix handle that.
