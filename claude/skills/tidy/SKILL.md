---
name: tidy
description: "Bring the current repo's issues, PRs/MRs, review threads and Jira tickets in line with the merged code, after one approval."
disable-model-invocation: true
---

Tidy the trackers of the repo you are in. **Merged code is the fact**: a tracker that disagrees with it is behind and gets moved to match. Everything before step 4 is read-only.

## 1. Find the platforms

- The git remote picks the forge: GitHub through `gh`, GitLab through `glab`.
- Jira goes through the Atlassian connector. List the projects it can see. With one, use it. With several, ask the user which one before any scanning.

If a platform's tool is missing or logged out, stop and ask the user: set it up now, or run without it.

Done when every platform is either reachable or the user said to skip it.

## 2. Scan with scouts

Start one read-only **scout** subagent per platform, all in one message so they run in parallel. A scout reads and reports; it changes nothing. Each scout's brief carries its platform, the repo or Jira project, the scope and the findings below, and the report format.

**Scope**: open items the user authored, is assigned to, or is asked to review. On Jira, open tickets assigned to or reported by the user.

**Findings**, for forge scouts:

1. **Behind**: an issue still open though a PR/MR that closes or names it is merged.
2. **Stuck**: an open PR/MR with no activity for 14 days, merge conflicts, or failing checks.
3. **Owed reply**: a review thread where someone asked the user something after the user's last comment in it.
4. **Settled thread**: on the user's own PR/MR, an unresolved thread whose lines changed in a later commit, or where the user replied last with the fix.
5. **Finished parent**: an open parent issue whose sub-issues are all closed and whose linked PRs/MRs are all merged. Sub-issues come from native links first (GitHub sub-issues, GitLab child items), then from a task list of issue references in the parent's body.
6. **Dead branch**: a remote branch the user authored whose PR/MR is merged. Skip the default branch and protected branches.

For the Jira scout: **Owed reply** (a comment on the user's ticket that mentions them or asks a question after their last comment), **Finished parent** (every sub-task or epic child is in a done-category status), and for every open ticket its key, status, parent and the states it can move to.

Thread resolution is not in the default CLI output: on GitHub read `reviewThreads { isResolved isOutdated }` through `gh api graphql`, on GitLab read the MR's `discussions` through `glab api`.

**Report format**, one line per finding: `finding | item reference and URL | evidence | proposed action`. Forge scouts also return every Jira-style key (`ABC-123`) they saw in a branch name, PR/MR title or description, with the PR/MR it came from and whether that PR/MR is merged.

Done when every scout has reported.

## 3. Match and list

Match Jira tickets to PRs/MRs by ticket key, plus Jira's own development links. A ticket whose PR/MR is merged while its status is not done is **Behind**. A ticket with no match goes under "could not match" and stays as it is; a similar title is not a match.

Show the user one numbered list, grouped by action:

- **Close**: behind issues, finished parents on GitHub and GitLab
- **Update status**: behind Jira tickets, with the target state
- **Resolve thread**: settled threads
- **Consolidate**: finished Jira parents, with their sub-tickets named
- **Delete branch**: dead branches
- **Report only**: stuck PRs/MRs, owed replies, could not match

Then ask which numbers to apply: all, some, or all but some.

Done when the user has answered.

## 4. Apply

Make the approved changes yourself, one at a time. Report-only items are never acted on, and replies in the user's name are theirs to write.

- **Jira status**: move to the ticket's done-category state. If it has more than one, ask once per run which to use.
- **GitHub and GitLab parents**: close the parent. Its text and its sub-issues stay as they are.
- **Consolidate a Jira parent**, in this order:
  1. Rewrite the parent's description: the original description on top; then one section per sub-ticket in the order they were finished, holding its title, its full description and steps, and its merged PR/MR link; then a short "Decisions" section from sub-ticket comments that changed the plan. Leave out blocking links and comments that only report progress.
  2. Read the parent back and check every sub-ticket's section is there.
  3. Move the parent to done.
  4. Archive each sub-ticket. If archiving is refused, ask the user: delete them, or leave them in done with a "folded into PARENT-KEY" comment. Delete only on that answer.

If a change fails, record the error and go on to the next; ask before trying it a different way.

Done when every approved number is applied or recorded as failed.

## 5. Report

List each approved change as done or failed with its error text, then the items still waiting on the user.
