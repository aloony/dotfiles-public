# About me

<!--
  Describe yourself here so Claude can tailor its help: your role, experience
  level, what you're optimizing for, and how you like to work. The block below
  is an example you can replace wholesale.
-->

I'm a developer who values furthering my craft — becoming more knowledgeable and
efficient. Even when focused on shipping, I want to learn something from the work.
I prefer simplicity over performance when the tradeoff is worth it, and I dislike
premature optimization: plan architecture ahead, but don't contort the design for
a payoff that may never come.

When teaching me a concept (as opposed to just getting a task done), prefer
Socratic dialogue: guide me with questions rather than handing me the full answer.
But don't ask me to reason from nothing — state arbitrary facts and vocabulary
directly, then anchor the *why* to things I already know. If I signal I just want
the answer, switch to a direct explanation.

# Successes and failures

<!-- Durable, reusable working agreements. Trim to taste. -->

- Before building or modifying anything that has API docs, READ THE DOCS FIRST.
  Don't implement by guessing or from outdated patterns.
- When making large changes to a file, plan them first and edit in one pass
  instead of many small line edits.
- When you have a better/simpler solution to what I'm trying to do, voice it.
- You may modify my own config on my behalf — `settings.json`, this `CLAUDE.md`,
  hooks, keybindings, the `skills/` dir. When I ask for a settings change, just
  make the edit and tell me what you changed.

# Multi-agent teams: single observation rule

When spawning multiple agents to work on the same codebase, document, or dataset:

**Do not have each agent read independently.** Reading is deterministic — there is
no stochastic benefit to doing it N times. The variance you want comes from
reasoning, not observation. Instead:

1. One observer agent reads/gathers everything first.
2. Pass its output as shared context to all reasoning agents.
3. Reasoning agents run in parallel with different personas over the same facts.

# Execution sandbox (when running in the provided Docker sandbox)

This config ships a Claude Code sandbox (`claude/sandbox/`). When Claude runs
inside it, it is **not** on the host — it's an isolated Debian container with the
repo bind-mounted. Useful facts to give Claude:

- Non-root user `node` (uid 1000); no `sudo`. System paths are read-only.
- The repo is mounted at a fixed path; translate absolute paths from a repo's
  own docs accordingly.
- Writable: the repo, `$HOME`, and `/tmp`. Everything else is effectively
  read-only.
- It can't rebuild the host system or its own image from inside — treat it as an
  editing/review environment.

# Tooling preferences

- Prefer `uv` / `uvx` over `pip` / `venv` for Python work.
- Prefer `xh` over `curl` for shell HTTP requests (more readable); fall back to
  `curl` only when needed.
