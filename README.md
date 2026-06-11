# skillbox

An open, tool-agnostic collection of **Agent Skills** — reusable capabilities for AI
coding agents. Each skill is a folder under [`skills/`](skills/) containing a `SKILL.md`
in the open [Agent Skills format](https://agents.md/) (the same `SKILL.md` convention is
discovered natively by Claude Code, OpenCode, OpenClaw, OpenAI Codex, Cursor, and Gemini
CLI). Browse, copy, or install whichever you need.

## Skills

| Skill | What it does |
|-------|--------------|
| [`pypto3-digest`](skills/pypto3-digest/) | Weekly multi-repo **git activity digest** — a cited, portable HTML/Markdown analysis (themes, progress, risks, what's stalled) across a configurable set of repositories. |

_More to come._

## What a skill is

A skill is just a folder with a `SKILL.md` — YAML frontmatter (`name`, `description`)
followed by Markdown instructions — plus any supporting scripts, examples, or config.
That format is portable: any agent that supports Agent Skills can discover and load it.
The instructions are plain prose and the helper scripts are plain `bash`, so nothing here
is tied to one vendor.

## Installing a skill in your agent

Each agent discovers `skills/<name>/SKILL.md` from a skills directory (project-local or in
your home config). Point your agent at this repo, or copy the skill folder into place:

- **Claude Code** — `cp -r skills/<name> ~/.claude/skills/`, then invoke `/<name>`.
- **OpenCode** — drop it in your project or `~/.config/opencode/skills/<name>/`; OpenCode
  loads it on demand via its skill tool. See [OpenCode skills docs](https://opencode.ai/docs/skills/).
- **OpenClaw** — place it under OpenClaw's skills directory (`skills/<name>/SKILL.md`).
- **Codex / Cursor / Gemini CLI** — put the folder in the tool's skills path; all read the
  same `SKILL.md` standard.

This repo also ships an [`AGENTS.md`](AGENTS.md) so AGENTS.md-aware agents understand the
layout. Some skills include an optional `*.skill` bundle for the Claude desktop ("Cowork")
one-click installer — that file is Cowork-only and safe to ignore elsewhere.

Each skill folder has its own `README.md` with setup specific to that skill.

## Adding a new skill (convention)

```
skills/
└── <skill-name>/
    ├── SKILL.md              # required — name + description frontmatter, then instructions
    ├── README.md             # what it does, install, usage
    ├── scripts/              # optional helper scripts (keep them portable: bash/python)
    └── examples/             # optional sample output
```

Keep each skill self-contained and vendor-neutral, document it in its own `README.md`, and
add a row to the table above. Runtime data and local config are git-ignored (see
`.gitignore`) so nothing machine-specific gets committed.

## License

MIT — see [LICENSE](LICENSE). Contributions and reuse welcome.
