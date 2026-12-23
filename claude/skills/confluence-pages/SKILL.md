---
name: confluence-pages
description: Edit and check Confluence pages without rereading them. Use when creating, updating, restyling or visually checking a Confluence page.
---

# Confluence pages

A full read of a long page costs about 35,000 characters, so each page is read in full **once per task**.

1. **Read once.** `getConfluenceContent` with `detail: full`. Save the `data-local-id` of every block you may change, and the `snapshotToken`.
2. **Edit by ID.** `updateConfluenceContent` with `edits` (`replaceNode`, `insertNodeAfter`, `appendNodeToEnd`). Each update returns the next `snapshot.token`: pass it to the next edit of that page. To get only a fresh token, read with `detail: outline`. Read in full again only when an edit answers `snapshot_stale`.
3. **Edit different pages in one message.** Edits to the same page go one after another.
4. **Send a sweep to a subagent.** When a task needs the full text of three or more pages, a subagent reads them and returns only the IDs and lines that matter.
5. **Look at it.** Call `executeRead` with `exportConfluenceContent` and `{contentId, format: "pdf"}`. Write each `downloadUrl` to `<scratchpad>/<page id>.url`, then run:

   ```bash
   ~/.claude/skills/confluence-pages/view-page.sh <scratchpad>/pages <scratchpad>/<page id>.url
   ```

   Read the `<page id>-0.png` it prints: up to four PDF pages side by side per image. The link expires, so export and view in the same turn.

**Done when** every page you edited has been looked at after its last edit. For the same small edit across many pages, look at one and say so.

Page style: short plain sentences, tables for facts, one TL;DR and one link per entry in a contents list. Pages in a series have previous and next links at the top and the bottom.
