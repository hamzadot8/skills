---
name: ship-issue
description: "Take an issue to open PRs: vertical slices, a review loop per slice, a browser run with screenshots, then the share message."
disable-model-invocation: true
---

Ship the issue or task the user names. "Skill X" below means: call it with the Skill tool, or read `~/.claude/skills/X/SKILL.md` and follow it when the tool doesn't list it.

## 1. Agree on the plan

Read the issue, its parent spec, the repo's CLAUDE.md and the code it touches. If a requirement has a gap, or the user asked to be grilled, run the `grilling` skill before writing code. Then list the **vertical slices**, each a thin piece that works end to end and can be reviewed alone.

Done when every acceptance criterion belongs to a slice and no question is open.

## 2. Build each slice

Work on a well-named branch in each repo the issue touches. Take the slices in order. Give each slice its own fresh subagent, so no context grows across slices. Its brief carries the slice, the acceptance criteria, the files to start from, and this: read the line ranges you need straight from the source files, and keep command output short enough to come back whole.

For each slice:

1. Write the code and its automatic tests.
2. If it changes an interface, apply the `better-interface` skill. If it adds or changes animation, apply `emil-design-eng`.
3. Run the `code-review` skill on the slice. Fix what it finds and review again until a round finds nothing that needs fixing.
4. Run the repo's tests, lint and type checks, then commit the slice.

Done when every slice is one commit with its checks passing.

## 3. Run it in the browser

Start the app with the project's run skill, on a scratch database. Walk every flow the issue changes in the built-in browser, including one error case, and save a screenshot of each result. Fix what breaks as a new commit, through the loop in step 2.

If something blocks the run (a login, a key, a service), try the run skill's seeded accounts, then go on to step 4 with what you have and name the missing checks there. The PRs open either way.

## 4. Open the PRs

One PR per repo, described with the `visual-pr` skill. For a stacked PR, name the PR it sits on and say in the body: "Merge with **Create a merge commit**; a squash breaks the PRs above it."

Add the screenshots as PR comments. If they can't be uploaded, give the user their absolute paths to drag in.

Tick the acceptance criteria that were checked and update the issue's status. Then stop the servers you started and remove the worktrees this task made.

## 5. Report

Start with the share message, as plain Markdown outside a code block so the user can paste it:

**Issue: <title> ([#<n>](<issue url>))
<PRs/MRs links>
