---
name: todo
description: Manage the user's persistent todo list — add, list, or remove items. Use when the user wants to track a task for later ("add a todo", "remind me to…"), mark something done (which removes it), or review what's outstanding. Items are also surfaced automatically at session start by a SessionStart hook.
---

# Todo list

A persistent personal todo list at **`~/.claude/todos.md`**. That path is bind-mounted from the versioned profile file `claude/profiles/personal/todos.md` in the dotfiles repo (same as `settings.json`, `CLAUDE.md`, and `skills/`), so edits are git-tracked and sync across machines on pull. Always operate via the `~/.claude/todos.md` path — it's stable in every project, whereas the repo path only exists when the dotfiles repo is the working dir. A `SessionStart` hook reads it to remind the user of open items at the start of every session.

## Store format

One item per line, under a `# Todos` header:

```
# Todos

- 2026-06-18 rebuild the sandbox image
- 2026-06-18 install uv in the Dockerfile
```

- There is **no "done" state**: completing an item just removes its line. The list only ever holds outstanding items.
- The `- ` bullet prefix is **load-bearing**: the SessionStart hook greps for lines matching `^- ` to list items. Never change that prefix shape.
- After the bullet comes the date the item was added (the `currentDate` from session context), then the text.

## Indexing

Items have a **1-based index** that is *not stored in the file* — it's computed from position so nothing needs renumbering when items are added or removed. The index counts items in file order: the first `- ` line is `1`, the second `2`, and so on. This is the same numbering the SessionStart hook prints, so an index the user saw at session start refers to the same item here.

When listing, print each item prefixed with its number, e.g. `1. 2026-06-19 rebuild the sandbox image`.

## Operations

Read the argument after `/todo`, then edit `~/.claude/todos.md` with the Edit/Write tools. If the file doesn't exist, create it with the `# Todos` header first.

- **add `<text>`** — append `- <today's date> <text>`.
- **list / show** (also the default when no subcommand) — Read the file; show items each prefixed with its index `1.`, `2.`, …. If there are none, say so plainly.
- **done / complete / remove / delete `<match>`** — delete the matching line (completing an item just removes it). `<match>` may be an **index** (e.g. `remove todo 1`, `done 2`) or a text substring.

## Notes

- Always Read the file before editing.
- If `<match>` is a bare integer, treat it as an index (1 = first open item). Otherwise match by case-insensitive substring; if more than one item matches, show the candidates and ask which one before acting.
- Keep edits surgical — one line per operation. Indexes are computed on the fly, so no renumbering is ever needed.
