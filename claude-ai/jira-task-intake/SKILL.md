---
name: jira-task-intake
description: Interview the user about a piece of work, then create it as a Jira issue and place it in the right sprint. For large pieces of work, break it into subtasks and create those under the parent too. Use this skill whenever the user says "create a ticket/task/issue", "add this to Jira", "put this in sprint X", "log this", "break this down into subtasks", "split this task", or invokes /jira-task-intake, even when they give only a one-line description of the work.
---

# Jira Task Intake

The user wants to hand over a piece of work in a sentence or two, answer a few quick questions, and have it land in Jira correctly: right project, right issue type, right sprint, and (for big work) broken into subtasks. Your job is to make that feel effortless: ask only what you can't figure out yourself, then do all the Jira plumbing.

## Known defaults for this user's Jira

These were learned from real use. Treat them as starting points, and re-check if a call fails.

- Site: `<site>.atlassian.net`, cloudId `<cloud-id>`
- Default project: **<project name>**, key `ABC` (board id `<board-id>`). Note it may not appear in `getVisibleJiraProjects`; it still accepts issue creation.
- Issue types in ABC: `Epic`, `feature`, `Bug`, `Technical Debt`, `Research`, `Subtask`. There is **no `Task` type**. Refactors and cleanups map to `Technical Debt`; new capability to `feature`; investigations/spikes to `Research`.
- Sprint field: `customfield_10020`. Set it with the numeric sprint id, e.g. `{"customfield_10020": 123}`.
- Sprints are named like `ABC Sprint 6 a`. Users will say "sprint 6a"; match loosely (ignore case, spaces, the `ABC` prefix).
- Main epic seen so far: `ABC-1`.

## Step 1: Gather what you need

Start from whatever the user already said. Pull out anything you can (summary, component/repo names like `billing_api`, sprint, size). Then ask only for what's missing, in a single round. Use the `ask_user_input_v0` tool for choices with a small fixed set of answers (issue type, sprint, single task vs. breakdown) and ask open questions in a short prose line alongside.

Before asking about sprints, fetch the real options so the buttons show actual sprint names (see "Finding sprints" below). Offer the active sprint and future sprints; don't offer closed ones.

What to establish:

1. **What the work is**: enough for a clear summary line and a 1–3 sentence description. If the user's phrasing is already a good summary, use it as is.
2. **Issue type**: suggest the most fitting one from the list above and let them override.
3. **Sprint**: active or a specific future sprint, or backlog (no sprint).
4. **Single task or breakdown**: if the work is clearly large (multiple components, multiple deliverables, words like "build", "implement end-to-end", "migrate"), propose a breakdown. Otherwise create one issue.
5. Optional, ask only if it seems to matter or the user tends to set them: parent epic, assignee, priority, labels.

Don't ask about things that have obvious defaults (project = ABC, priority = Medium). Mention the default in your summary instead so the user can correct it.

## Step 2a: Single task

1. Create the issue with `createJiraIssue` (projectKey, issueTypeName, summary, description in markdown). If it should sit under an epic, pass the epic key via `additional_fields: {"parent": {"key": "ABC-1"}}`.
2. Set the sprint with `editJiraIssue` → `{"customfield_10020": <sprintId>}`.
3. Verify with `getJiraIssue` requesting `["customfield_10020"]`. The edit response doesn't show the sprint, so this check is the only way to confirm it landed.
4. Report back in one or two lines: key with link, type, sprint, and anything you defaulted.

If creation fails on issue type, read the `allowedValues` in the error, pick the best fit, retry, and tell the user which type you used.

## Step 2b: Large task → parent + subtasks

1. **Draft the breakdown first and show it to the user before creating anything.** Creating 8 issues and then deleting them is messy, so a quick confirmation is worth it. Present the parent summary and a numbered list of subtasks, each with a short summary and a one-line description.
2. Good subtasks are:
   - independently completable by one person in roughly a day or two,
   - phrased as outcomes ("Expose workload families as an MCP resource") rather than activities ("Work on resource"),
   - ordered so dependencies come first,
   - typically 3–8 in number. If you need more than ~10, the parent is probably an epic, so suggest that instead.
   - Include testing/docs subtasks only where they're real work, not as padding.
3. After the user confirms (or edits), create the **parent** with the chosen type (e.g. `feature`), then set its sprint and verify, as in 2a.
4. Create each subtask with `issueTypeName: "Subtask"` and `parent: "<PARENT-KEY>"`. Subtasks inherit the parent's sprint automatically in Jira, so don't try to set `customfield_10020` on them.
5. Report: parent key + link, sprint, and the list of subtask keys with their summaries.

If a subtask creation fails partway, stop, tell the user which ones were created and which weren't, and offer to retry the rest. Never silently skip one.

## Finding sprints

There's no direct "list sprints" tool, so read sprint objects off issues:

```
JQL: project = ABC AND sprint in openSprints()      → active sprint(s)
JQL: project = ABC AND sprint in futureSprints()    → upcoming sprints
fields: ["summary", "customfield_10020"]
```

Each issue's `customfield_10020` is an array of `{id, name, state}`. Collect unique sprints where `state` is `active` or `future`. A future sprint with no issues in it won't show up this way. If the user names a sprint you can't find, say so and ask them to add any issue to it from the board (or give you the sprint id), rather than guessing.

## Tone

Keep the interaction quick. The user's goal is to spend as little time in Jira as possible. One round of questions, one confirmation for breakdowns, one short report at the end.
