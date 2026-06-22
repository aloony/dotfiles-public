---
name: docs
description: Capture and recall documentation discovered during work, organized per knowledge/operation domain. INVOKE PROACTIVELY (no user request needed) when you learn durable, reusable facts about how some external system works — an API's endpoints/auth, a specific tool instance's config and conventions, a service's quirks — so a future session can recall them instead of re-discovering. ALSO invoke at the start of work that touches such a system, to check for already-cached docs before searching the web or guessing. ALSO when the user explicitly asks to save, look up, or manage local docs ("save these docs", "what do we know about X", "/docs").
---

# Local documentation cache

A persistent, per-domain documentation store at **`~/.claude/docs/`**. It survives container recreation (mounted state dir). The point: discover something once, save it, recall it cheaply forever after — instead of re-fetching API docs or re-deriving how a system is configured every session.

## What a "domain" is

A **domain = one distinct body of knowledge tied to one specific source/instance** — not a generic tool category. The slug names the *instance*, never just the tool:

- `jira-acme`, `jira-sideproject` — two separate domains, because they are two different Jira instances with different projects, workflows, and docs. **Split them even though both are "Jira".**
- `stripe-api`, `internal-deploy-pipeline`, `postgres-analytics-db`, `acme-design-system` — each a self-contained area of operation.

**The rule:** decide the domain by *source identity* (base URL, instance/account, repo, host — whatever uniquely identifies the source), not by tool type. If the source identity of what you're reading does not match any existing domain's identity, create a **new** domain even if an identically-typed one already exists.

## Storage layout

```
~/.claude/docs/
  INDEX.md                  # registry: one line per domain
  <domain-slug>/
    _meta.md                # what this domain is + its discriminating source identity
    <topic>.md              # captured docs, one file per topic/area
```

- **`INDEX.md`** — the routing table, loaded first to find domains. One line per domain:
  `- [<domain-slug>](<domain-slug>/) — <one-line description incl. the identity that distinguishes it, e.g. base URL>`
- **`_meta.md`** — frontmatter-free; states what the domain covers and, critically, the **source identity** that tells it apart from sibling instances (e.g. `Instance: https://acme.atlassian.net`). This is how a future session routes correctly.
- **`<topic>.md`** — the actual notes: endpoints, schemas, auth flows, config conventions, CLI invocations, gotchas. Lead each fact with where it came from (URL or file path).

## Capture protocol

When you've learned a durable fact worth keeping:

1. **Route to a domain.** Read `INDEX.md`. Match what you learned to a domain by its source identity (check `_meta.md` if ambiguous). If nothing matches, create a new domain: make `~/.claude/docs/<slug>/`, write `_meta.md` (state the identity), and add a line to `INDEX.md`.
2. **Pick a topic file.** Group by area (`auth.md`, `webhooks.md`, `rate-limits.md`, `conventions.md`). Reuse an existing one over making a near-duplicate.
3. **Write the fact**, concise and reusable, sourced. Update existing notes in place rather than appending contradictions — delete what's now wrong.

**Capture:** API endpoints/params/auth, schema shapes, config patterns and conventions, non-obvious behavior and quirks, exact working commands, version-specific caveats.
**Do NOT capture:** secrets/tokens/passwords/PII, ephemeral state (current ticket numbers, today's values), anything already plainly in the working repo, or facts you only needed for this one task.

## Recall protocol

Before fetching external docs or guessing how a system works, **check the cache first**: read `INDEX.md`, and if a domain matches the system you're about to touch, read its `_meta.md` + the relevant topic file. Prefer cached facts; if they look stale or wrong, verify, then update the file.

**For CLI binaries, try `--help` (or `<tool> help`, man page) before going to the web.** If the tool's own `--help` output fully and accurately covers what's needed, that *is* the documentation — capture it from there and don't bother fetching external docs. Reach for the web only when the built-in help is missing, ambiguous, or insufficient for the task. Lead the captured fact with its source either way (e.g. ``xh --help`` vs a URL).

## Invoked operations (`/docs <args>`)

- **save / capture `<what>`** — run the capture protocol for what was just learned (also do this proactively, unprompted, per the description above).
- **list / show** (default, no args) — read `INDEX.md`; list domains and their identities. Say so plainly if empty.
- **show `<domain>`** — read that domain's `_meta.md` and topic files.
- **find `<query>`** — `rg` across `~/.claude/docs/` and report hits with their domain/topic.
- **forget `<domain>` or `<domain>/<topic>`** — delete the file/dir and prune its `INDEX.md` line. Confirm before removing a whole domain.

## Notes

- Always Read a file before editing it; keep `INDEX.md` in sync with the directories on every create/delete.
- Slugs are kebab-case and instance-specific (`jira-acme`, not `jira`).
- Never write credentials into these files — they are plaintext on disk.
