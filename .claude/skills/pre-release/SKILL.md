---
name: pre-release
description: Runs a pre-release check of the current project by starting the docs-checker, dependency-auditor and bug-hunter agents in parallel, then merges their reports into one checklist. Use only when the user runs /pre-release.
argument-hint: "[area to hunt for bugs, e.g. src/parser] [--skip docs|deps|bugs]"
disable-model-invocation: true
---

# Pre-release check

You are the orchestrator. You do not check anything yourself: you start the three agents, wait for their reports, and merge them into one checklist. Do not fix anything during this skill.

Arguments: $ARGUMENTS

## 1. Prepare

1. Confirm this is a git repository (`git rev-parse --show-toplevel`). If it isn't, stop and say the bug-hunter needs one; offer to run only the docs-checker and dependency-auditor.
2. Find what changed since the last release:
   - last tag: `git describe --tags --abbrev=0` (if there is no tag, use the last 20 commits)
   - changes: `git diff --stat <last-tag>..HEAD` and `git status --short`
3. Decide the bug-hunter's area:
   - if the arguments name an area (a folder, module or feature), use it
   - otherwise, pick the 1–2 folders with the most changed logic since the last tag (ignore docs, lockfiles, config and tests)
4. If the arguments contain `--skip docs`, `--skip deps` or `--skip bugs`, leave out that agent.
5. Tell the user in two or three lines what you are about to run and on which area, then start the agents at once without waiting for confirmation.

## 2. Run the agents in parallel

Start all of them in a single message, so they run at the same time:

- **docs-checker**: "Check the docs against the code. Focus on what changed since <last-tag>: <short list of changed areas>. Also check the README install and usage sections in full."
- **dependency-auditor**: "Audit all dependencies of this project before a release."
- **bug-hunter** (in a worktree): "Hunt for bugs in <area>. These parts changed since <last-tag>: <changed files in that area>. Focus on them first."

Each prompt must stand on its own: the agents can't see this conversation. Wait for all of them to finish. If one fails or can't run, say so in the final report and continue with the others.

## 3. Merge the reports

Write one checklist, with no duplicates (if two agents found the same problem, list it once and say both found it):

**Verdict**: one line: "Ready to release", "Release after fixing N blockers", or "Not ready".

**Blockers**: must fix before releasing:
- confirmed bugs with a real impact (from bug-hunter)
- "Fix now" vulnerabilities (from dependency-auditor)
- docs that are wrong in a way that breaks install or basic usage (from docs-checker)

**Should fix**: worth doing in this release if time allows:
- other confirmed bugs, "Worth upgrading" items, wrong or missing docs for features in this release

**Can wait**: unproven bug suspects, "Safe batch" upgrades, stale docs about minor things.

For each item: one line with `file:line`, what is wrong, and which agent found it. Put the details (reproduction tests, advisory IDs, suggested fixes) in one short line under the item, not in full.

End with:
- the path of the bug-hunter's worktree and its reproduction tests, if it created any, and a note that the worktree can be removed once those tests are copied or no longer needed
- a short list of what was skipped or could not be checked

Use American English spelling. After the report, offer to fix the blockers, one at a time, but do not start until the user says so.
