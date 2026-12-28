# Skills

The skills, instructions and settings I use with [Claude Code](https://claude.com/claude-code), and a map of how I work with them. My `~/.claude` folder links here, so an edit on my machine is already an edit in this repo.

- [How I work](#how-i-work)
  - [Grill, slice, build](#1-grill-slice-build)
  - [The review loop](#2-the-review-loop)
  - [Watched browser run](#3-watched-browser-run)
  - [Ship and hand off](#4-ship-and-hand-off)
  - [Review a teammate's PR](#5-review-a-teammates-pr)
  - [Answer review comments](#6-answer-review-comments)
  - [Bug and ticket triage](#7-bug-and-ticket-triage)
  - [Interface redesign](#8-interface-redesign)
  - [Learn it, then defend it](#9-learn-it-then-defend-it)
  - [Explain it to other people](#10-explain-it-to-other-people)
  - [Retro into rules](#11-retro-into-rules)
- [House rules](#house-rules)
- [Where my time leaks](#where-my-time-leaks)
- [What is in here](#what-is-in-here)
- [Set up a new machine](#set-up-a-new-machine)
- [Sources and licences](#sources-and-licences)

## How I work

I drew these diagrams from my own agent sessions between 31 October and 23 December 2026. In that time I typed 1,191 messages, compacted the context 87 times, and my agents started 604 subagents. About a third of those subagents were reviewers.

The short version is that I decide and the agent executes. I answer questions, rule on findings, watch the result run, and say when to commit and merge.

```mermaid
flowchart TD
    idea([Idea, ticket or bug]) --> triage[Triage]
    triage --> grill[Grill]
    grill --> build[Build in slices]
    build --> review[Review loop]
    review -- next slice --> build
    review --> run[Watched browser run]
    run -- bug --> build
    run --> ship[Ship the PR]
    ship --> comments[Answer comments]
    comments --> merged([Merged])
    merged --> retro[Retro]
    merged --> learn[Learn and explain]
    retro -. better skills and rules .-> grill
    learn -. design flaw found .-> grill
```

### 1. Grill, slice, build

This is my main workflow. I describe a goal, usually by dictating it, and the agent questions me until nothing is open. Then it builds thin slices that each work end to end. The plan lives in a file or a ticket, so I can compact the context without losing it.

```mermaid
flowchart TD
    subgraph me [Me]
        goal([Describe the goal])
        answer[Answer by number]
        compact[Compact the context]
        go[Say commit]
    end
    subgraph agent [Agent]
        ask[Ask numbered questions,<br/>each with a recommended answer]
        settled{Anything open?}
        plan[Write the plan as<br/>vertical slices]
        commit[Commit the slice]
        more{More slices?}
    end
    subgraph subs [Subagents]
        explore[Map the code]
        slice[Build one slice<br/>with its tests]
        loop[[Review loop]]
    end
    goal --> explore --> ask --> answer --> settled
    settled -- yes --> ask
    settled -- no --> plan --> compact --> slice --> loop --> go --> commit --> more
    more -- yes --> slice
    more -- no --> done([Watched browser run])
```

Skills: `grilling`, `grill-with-docs`, `domain-modeling`, `to-spec`, `to-tickets`, `codebase-design`. `ship-issue` now runs the whole chain from one command.

### 2. The review loop

A slice is not done until a fresh reviewer finds nothing to fix. Two or three rounds is normal.

```mermaid
flowchart LR
    diff([Slice is written]) --> checks[Run tests,<br/>lint and types]
    checks --> std[Standards reviewer]
    checks --> spec[Spec reviewer]
    checks --> bugs[Bug reviewer]
    std --> found{Findings?}
    spec --> found
    bugs --> found
    found -- yes --> fix[Fix them] --> checks
    found -- no --> commit([Ready to commit])
```

Skills: `code-review`, `ponytail-review`, `deslop`, `simplify`. For high-risk changes, `interrogate` asks several models.

### 3. Watched browser run

Passing tests are not enough for me. I want to see the feature work, so the agent drives the real app while I watch, or it gives me a login and I test it myself.

```mermaid
sequenceDiagram
    actor Me
    participant Agent
    participant App as Local app
    participant PR
    Agent->>Me: Slice is ready, please restart the servers
    Me->>App: Restart
    Me->>Agent: It's up
    loop Until the whole flow works
        Agent->>App: Walk the full user journey
        App-->>Agent: Screens, logs, traces
        Me->>Agent: Redirect, or point at a gap
        opt Something is wrong
            Agent->>Agent: Fix, then review the fix
            Me->>App: Restart
        end
    end
    Agent->>App: Clean up test data and cloud resources
    Agent->>PR: Attach screenshots and traces
```

Each project has its own run skill for this. I had one written after explaining the same steps too many times.

### 4. Ship and hand off

I open one PR per repo. Large work becomes a stack of PRs, one per slice, merged in order.

```mermaid
sequenceDiagram
    actor Me
    participant Agent
    participant Host as Git host and CI
    participant Team
    Me->>Agent: Commit and push
    Agent->>Host: Readable commits, then a PR with a visual description
    loop Until CI is green
        Host-->>Agent: Failure
        Agent->>Host: Diagnose, fix, push
    end
    Me->>Agent: Give me the links and the review order
    Agent-->>Me: Short list, ready to paste
    Me->>Team: Send it
    Team-->>Host: Review
    Me->>Host: Merge, or tell the agent to
    Agent->>Host: Update tickets, remove the worktree
```

Skills: `visual-pr`, `show-me`.

### 5. Review a teammate's PR

The agent finds, I judge. Nothing gets posted until I have ruled on it.

```mermaid
sequenceDiagram
    actor Me
    participant Agent
    participant Subs as Review subagents
    participant Mate as Teammate's PR
    Me->>Agent: PR link
    Agent->>Mate: Read the diff and the linked issue
    par Independent reviews
        Agent->>Subs: Standards
        Agent->>Subs: Spec
        Agent->>Subs: Bugs and over-engineering
    end
    Subs-->>Agent: Findings
    Agent-->>Me: One numbered list
    Me->>Agent: Per item: report, suggest or drop
    Agent->>Mate: Post the comments I approved
    loop Until it is ready
        Mate-->>Me: New commits
        Me->>Agent: Check again
    end
    Me->>Agent: Approve
```

### 6. Answer review comments

```mermaid
flowchart TD
    c([New comments]) --> explain[Agent explains<br/>each one]
    explain --> restate[I restate it<br/>in my own words]
    restate --> right{Did I get it?}
    right -- no --> explain
    right -- yes --> decide{My call}
    decide -- fix --> fix[Agent fixes,<br/>I approve the commit]
    decide -- disagree --> push[Reply with the reason]
    decide -- not my area --> owner[Ask the code's owner]
    fix --> reply[Reply in the thread,<br/>update the PR text]
```

### 7. Bug and ticket triage

```mermaid
flowchart TD
    r([Message, ticket, failed CI job<br/>or a bug I hit]) --> real{Real, and still there?}
    real -- already fixed --> close[Comment on the ticket]
    real -- yes --> cause[Find the cause in code,<br/>logs, traces and CI]
    cause --> whose{Whose is it?}
    whose -- someone else's --> msg[Draft a message for them]
    whose -- mine, small --> fix[New branch, fix, PR]
    whose -- mine, large --> grill([Grill, slice, build])
    whose -- unrelated to this task --> ticket[Ticket or separate PR]
```

Skills: `how` for what the code does, `why` for the reason it does it.

### 8. Interface redesign

Usually in this order: direction first, interface details second, motion last.

```mermaid
flowchart TD
    s([Existing site or dashboard]) --> inv[Inventory the current UI]
    inv --> dir[impeccable proposes a direction]
    dir --> taste{Do I like it?}
    taste -- no, re-roll --> dir
    taste -- yes --> build[Build it and write DESIGN.md]
    build --> better[better-* audits:<br/>layout, type, colour, writing, accessibility]
    better --> motion[Emil Kowalski's motion skills:<br/>find, build and review animations]
    motion --> finish[Finish review in the browser]
    finish -- gaps --> build
    finish -- good --> pr([PR])
```

### 9. Learn it, then defend it

I don't want to ship code I can't explain. For study, the agent checks my work and leaves the solving to me.

```mermaid
flowchart TD
    q([Something I don't<br/>understand well]) --> kind{Studying, or<br/>my own project?}
    kind -- studying --> lesson[Short lesson] --> try[I write the code] --> judge[Agent judges it,<br/>no solution given]
    judge -- not yet --> try
    judge -- correct --> quiz[I explain it back]
    kind -- project --> walk[Walkthrough of<br/>how and why] --> clear{Clear?}
    clear -- too complicated --> walk
    clear -- yes --> quiz
    quiz --> can([I can defend it])
```

Skills: `teach` for studying, `poteto-teach` for explaining existing work.

### 10. Explain it to other people

This covers standup notes, decision documents, slide decks and demos for people who don't write code.

```mermaid
flowchart TD
    n([Meeting, approval<br/>or demo]) --> gather[Subagents gather history<br/>and evidence]
    gather --> draft[Agent drafts a page,<br/>deck or walkthrough]
    draft --> cut{Short and clear?}
    cut -- no, cut it --> draft
    cut -- yes --> present[I present it]
    present -- feedback --> draft
    present -- plan changed --> grill([Grill, slice, build])
```

Skills: `show-me`, `unslop`, `confluence-pages`.

### 11. Retro into rules

When I correct the agent twice for the same thing, the correction should become a rule, a skill or a lint check.

```mermaid
flowchart TD
    t([Long run finished, or I had<br/>to repeat myself]) --> retro[Agent reads the session<br/>and lists findings by number]
    retro --> rule{My verdict on each}
    rule -- ignore --> drop([Dropped])
    rule -- later --> backlog([Backlog])
    rule -- fix --> where{Can a machine check it?}
    where -- yes --> lint[Lint rule, hook or CI job]
    where -- no, every project --> global[Global CLAUDE.md or a guide]
    where -- no, one workflow --> skill[Skill]
    lint --> next([Next session starts better])
    global --> next
    skill --> next
```

Skills: `retro`, `writing-for-agents`.

## House rules

The agent-facing version is in [`claude/CLAUDE.md`](claude/CLAUDE.md). These are the ones I enforce most.

| Rule | Why |
|---|---|
| I say when to commit, push and merge | An agent once merged when I meant something else, and we had to revert it |
| Show me it works | Screenshots, a trace or a live run. "Done" has not always matched what I saw |
| Review until clean | One review pass misses things, and fixes add new bugs |
| Ask before assuming | A wrong guess costs a rebuild. A question costs a minute |
| Keep it short | Numbered lists I can answer by number. Long explanations go in a page |
| Use subagents for heavy reading | My main context stays small enough to think in |
| Small slices, separate scope | Unrelated findings get their own ticket or PR |
| Write simple code | Few comments, no nested ternaries, no duplication, no "just in case" code |
| Leave nothing behind | Remove finished worktrees, dead code and unused services |
| No AI attribution in git | Commits and PRs go out under my name |

## Where my time leaks

The same sessions show what slows me down.

| Leak | What I saw | What helps |
|---|---|---|
| Repeating the brief | I pasted one long task brief 14 times for 13 tasks | `ship-issue` holds the brief now |
| Asking whether the review ran | I had agreed the loop with the agent, but still had to ask about it on later slices | It is a step in `ship-issue` |
| Wrong direction found late | One prototype was built, tested and written up before I rejected it, even after a round of questions | Before building, have the agent say what it will build in a few lines |
| Design taste found late | First designs often miss, and I notice after the full build | Ask for two or three sketches first |
| Restarting servers by hand | Browser runs wait until I restart the app and say it's up | Let the project's run skill restart it |
| Very long sessions | Some threads run for weeks, and old decisions get argued again | One thread per task, with decisions kept in the plan |
| Close-out in pieces | I ask for the commit, PR text, ticket and worktree one at a time | Make close-out one step |

## What is in here

```text
claude/                  linked into ~/.claude
  CLAUDE.md              global instructions for every project
  settings.json          plugins, hooks, and which skills only run when I call them
  guides/                longer rules that CLAUDE.md points to
  agents/                subagent definitions
  skills/                every skill, mine and external
claude-ai/               backup of a skill that lives in my claude.ai account
licenses/                licences of the external skills
sync.sh                  adopts new skills and links everything
```

### Mine

| Skill | Use |
|---|---|
| [`ship-issue`](claude/skills/ship-issue/SKILL.md) | Takes an issue to open PRs: slices, review loop, browser run, handoff |
| [`tidy`](claude/skills/tidy/SKILL.md) | Brings a repo's issues, PRs/MRs, review threads and Jira tickets in line with the merged code, after one approval |
| [`confluence-pages`](claude/skills/confluence-pages/SKILL.md) | Edits and visually checks Confluence pages without rereading them |
| [`jira-task-intake`](claude-ai/jira-task-intake/SKILL.md) | Interviews me, then files the Jira issue in the right sprint. The live copy is in claude.ai, and this one has placeholders for my site's details |

### External

These are full copies, so a restore still works if a source disappears. Some have small local edits.

| Source | Skills |
|---|---|
| [mattpocock/skills](https://github.com/mattpocock/skills) | `code-review` `codebase-design` `domain-modeling` `grill-with-docs` `grilling` `improve-codebase-architecture` `retro` `teach` `to-spec` `to-tickets` `writing-for-agents` |
| [janestreet/agent_skills](https://github.com/janestreet/agent_skills) | `socratic-tutor` |
| [cursor/plugins: pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan | `architect` `create-verification-skill` `how` `interrogate` `maintain-verification-skill` `poteto-teach` `unslop` `why`, and the `poteto-agent` subagent |
| [cursor/plugins: cursor-team-kit](https://github.com/cursor/plugins/tree/main/cursor-team-kit) | `deslop` |
| [humanlayer/skills](https://github.com/humanlayer/skills) | `show-me` `visual-pr` |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | `impeccable` and the `impeccable-*` subagents |
| [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | `better-accessibility` `better-colors` `better-interface` `better-layout` `better-motion` `better-typography` `better-ui` `better-writing` |
| [emilkowalski/skills](https://github.com/emilkowalski/skills) | `animate` `animate-expo` `animation-performance` `animation-vocabulary` `apple-design` `ask-emil` `ask-sonner` `break-ui` `choreograph` `emil-design-eng` `find-animation-opportunities` `fix-layout-shift` `gestures` `improve-animations` `learn-taste` `mobile-native` `pick-ui-library` `prototype` `remove-animations` `review-animations` `write-swift` |

Three more are installed by their own tools, so they are not copied here:

- [ponytail](https://github.com/DietrichGebert/ponytail) is a plugin. `settings.json` enables it.
- `rex` comes from the Rex CLI. Run `rex skill setup`.
- `find-skills` serves my other agents. Run `npx skills add vercel-labs/skills`.

## Set up a new machine

You need [Claude Code](https://claude.com/claude-code), git and [GNU Stow](https://www.gnu.org/software/stow/) (`brew install stow`).

```bash
git clone git@github.com:hamzadot8/skills.git ~/skills
~/skills/sync.sh
```

If `~/.claude` already has a `CLAUDE.md` or `settings.json`, Stow stops and names the file. Move it away and run the script again.

### Day to day

Editing a skill in `~/.claude` edits it here. After installing a new skill, run `sync.sh` to move it into the repo and link it. The script never commits, so check the diff for private details first. This repo is public.

```bash
~/skills/sync.sh
cd ~/skills && git add -A && git diff --cached
git commit -m "Add <skill>" && git push
```

## Sources and licences

External skills belong to their authors. Each licence is in [`licenses/`](licenses): MIT for all of them except Impeccable, which is Apache 2.0.
