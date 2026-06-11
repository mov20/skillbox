# AGENTS.md

Guidance for AI coding agents working in or with this repository.

## What this repo is

`skillbox` is a collection of portable **Agent Skills**. Each skill lives in
`skills/<name>/` and is defined by a `SKILL.md` (YAML frontmatter with `name` and
`description`, then Markdown instructions). Skills are vendor-neutral: the instructions are
plain prose and helper scripts are plain `bash`/`python`, so any agent that supports the
Agent Skills standard can load and run them.

## Layout

```
skills/<name>/
  SKILL.md      # the skill (required)
  README.md     # human docs for the skill
  scripts/      # optional helper scripts
  examples/     # optional sample output
```

## Conventions for contributors (human or agent)

- Keep every skill self-contained inside its folder; no cross-skill imports.
- Keep `SKILL.md` vendor-neutral — refer to "your agent" / "the user", not a specific tool.
- Helper scripts must run on macOS and Linux; avoid tool-specific assumptions.
- Never commit machine-specific config or runtime data — those are git-ignored.
- When adding a skill, also add a row to the table in `README.md`.

## Discovery

Skills are discovered from this repo's `skills/` directory (or copied into an agent's
skills path). This file follows the [AGENTS.md](https://agents.md/) open standard so
AGENTS.md-aware tools pick up the repo context automatically.
