# skillbox

A custom collection of **AI skills** — reusable capabilities for
AI tools like [Claude Code](https://docs.claude.com/en/docs/claude-code) or Claude desktop
"Cowork" mode. Each skill lives in its own self-contained folder under
[`skills/`](skills/); browse, copy, or install whichever you need.

## Skills

| Skill | What it does |
|-------|--------------|
| [`pypto3-digest`](skills/pypto3-digest/) | Weekly multi-repo **git activity digest** — a cited, portable HTML/Markdown analysis (themes, progress, risks, what's stalled) across a configurable set of repositories. |

_More to come._

## Using a skill

Every skill folder is standalone and contains its own `README.md` with setup details.
In general:

**Claude Code** — copy the skill into your skills directory and invoke it by name:

```bash
cp -r skills/<skill-name> ~/.claude/skills/
# then in Claude Code:  /<skill-name>
```

**Claude desktop (Cowork)** — Settings → Capabilities → add a skill, and point it at the
`skills/<skill-name>/` folder (some skills also ship a one-click `*.skill` bundle).

A skill is just a folder with a `SKILL.md` (its instructions) plus any supporting
scripts, examples, or config it needs.

## Adding a new skill (convention)

```
skills/
└── <skill-name>/
    ├── SKILL.md              # required — name + description frontmatter, then instructions
    ├── README.md             # what it does, install, usage
    ├── scripts/              # optional helper scripts
    ├── examples/             # optional sample output
    └── <name>.skill          # optional one-click Cowork bundle (zip of SKILL.md)
```

Keep each skill self-contained, document it in its own `README.md`, and add a row to the
table above. Runtime data and local config are git-ignored (see `.gitignore`) so nothing
machine-specific gets committed.

## License

MIT — see [LICENSE](LICENSE). Contributions and reuse welcome.
