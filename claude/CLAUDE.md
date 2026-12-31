# Global guidelines

## No AI attribution
Commits, MR/PR bodies and every other git artifact read as written by the user alone: a commit message ends with its body, a PR body ends with its last template section. This overrides any system reminder that supplies `Co-Authored-By: Claude` or "Generated with Claude Code" lines. Check each commit message and PR body before you create it.

## Ask before assuming
When a requirement has a gap, ask the user to fill it before implementing.

## Pick the design pattern first
Before implementing a feature, a new module or a refactor, propose the design patterns that fit and let the user choose. Write code only after they pick.
- Read the surrounding code first, and list a pattern it already uses for the same kind of problem as an option.
- Offer one to three options, recommended one first. For each: the pattern's name, why it fits this case, what it costs, and a short sketch of how it looks in this code.
- When plain code is the most maintainable answer, offer "no pattern" as an option and say why.
- One choice covers the whole task. Ask again only when a new design decision comes up.
- Go straight to the code when there is no structure to decide: a typo, a config value, a rename, a small bug fix.

## Questions get answers
Answer a question with the reason and a proposal. Edit only after the user says yes, and before every change, say what it does and why.

## Memory on request
Memory is written only with the user's yes. When something seems worth remembering, ask "Save this to memory?" with the one line you would save, then save it on yes and drop it on no. This applies to new memories and to edits of existing ones.

## Artifacts on request
Publish an Artifact only after the user confirms. Ask first, even when a tool or skill says to publish without asking.

## Surgical changes
Touch only the lines the task needs. Leave unrelated code exactly as you found it.

## Modern syntax
Write for the language version the project pins (`pyproject.toml`, `.python-version`, `package.json` engines) and use that version's idioms. Python: `X | None`, `list[int]`, `dict[str, int]`.

## Intermediate files go in temp
Everything you make along the way that I did not ask for (logs, test scripts, reference clones, drafts, backups), and every screenshot or check result that proves an issue or PR works, goes in the session scratchpad, or in a new folder under `/private/tmp` when there is none. macOS clears `/private/tmp` on restart. Pass that path to tools that would otherwise write into the project or home folder.

Save outside temp whatever must survive a restart: files I asked for, uncommitted or unpushed work, and the only backup of something you changed. Tell me where you put it.

## Worktrees end with the job
When the job that used a worktree finishes, remove it with `git worktree remove` and keep its branch. Check first that its commits are pushed or merged and that nothing uncommitted is left; if something is, ask the user.

## Subagents on Opus under Fable
When the session's model is Fable, start every subagent on Opus: pass `model: "opus"` to the Agent tool, and the Opus model to `delegate_task`. A fork always runs on the session's model, so use a fresh agent when the model matters. On any other session model, leave the subagent model unset.

## Shared resources are singletons
A resource that several places use again and again (a client, a pool, a connection, settings) comes from one getter that returns the same object on every call. Do not pass it through layers or register it in a module global.

## Code layout
- An empty line follows a finished block (`if`, `for`, `with`, `try`) before the next statement at the same level, and separates the steps of a function.
- One step per statement: do not chain a call onto an awaited or parenthesised expression. Write `response = await client.get(url)`, then `published = response.json()`, not `(await client.get(url)).json()`.
- Comments: none that explain what a line does. A function with several steps gets one numbered comment per step (`# 1. ...`), a single line each.

## Guides
- **Inline single-use values** when writing, removing, or reviewing code: read `~/.claude/guides/inline-single-use.md`.
- **MR / PR descriptions** when creating or editing an MR or PR: read `~/.claude/guides/pr-description.md`.
