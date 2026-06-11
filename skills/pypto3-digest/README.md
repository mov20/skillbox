# pypto3-digest

A weekly **git-activity digest** for a set of repositories — analysis, not a commit
list. It surfaces the *themes* of the week, what's progressing, what's notable or risky,
and what's stalled, with **every statement linked to the commit or PR that proves it**.
Output is a self-contained `summary.html` and `summary.md` you can email or open on any
machine.

Built for the multi-repo "pyPTOV3" ecosystem, but works for **any** set of git repos —
you just list them in a config file.

## How it works

Two decoupled pieces:

1. **The collector** (`scripts/collect.sh`) — plain bash. Clones/updates your repos and
   dumps the last N days of git history into a dated folder. No AI, no secrets; it uses
   your normal `git` auth.
2. **The skill** (`SKILL.md`) — runs inside Claude (Claude Code or Cowork). It reads the
   collected logs and writes the analysed, fully-cited digest.

```
your repos ──collect.sh──► DIGEST_HOME/DD-MM-YYYY/raw/*.log ──skill──► summary.html + summary.md
```

## Quickstart

```bash
git clone https://github.com/<you>/skillbox.git
cd skillbox/skills/pypto3-digest
cp digest.config.example digest.config
# edit digest.config — set DIGEST_HOME, DAYS, and your REPOS

bash scripts/collect.sh            # first run clones everything (can take a while)
```

Then install the skill in Claude (below) and ask: **"run pypto3-digest"**. It reads the
freshly collected logs and writes `summary.html` + `summary.md` into the dated folder
under `DIGEST_HOME`.

> Prerequisite: `git clone <your repo url>` must already work in your shell (SSH key or
> HTTPS token). The collector uses whatever auth you already have.

## Configuration (`digest.config`)

- `DIGEST_HOME` — where logs and digests are written (default `~/pypto3-digest-data`).
- `DAYS` — look-back window (default 7).
- `ECOSYSTEM_DOC` — optional path, inside one of your repos, to an architecture doc the
  skill uses to tell *design* changes from *development*. Leave `""` to skip.
- `REPOS` — one `"name|clone-url"` per line.
- `SCHED_HOUR` / `SCHED_MIN` / `SCHED_DOW` — when the weekly schedule runs.

## Installing the skill in Claude

**Claude Code:** `cp -r . ~/.claude/skills/pypto3-digest` then invoke `/pypto3-digest`.

**Cowork:** Settings → Capabilities → add a skill pointed at this folder, or double-click
the bundled `pypto3-digest.skill`.

## Scheduling (optional)

```bash
bash scripts/install-schedule.sh             # macOS → launchd, Linux → cron
bash scripts/install-schedule.sh --uninstall # remove
```

macOS users can also just **double-click `scripts/collect.command`** for a manual refresh.

**Fully automated analysis.** The scheduler only refreshes the *data*. To also produce the
digest automatically, either create a Cowork scheduled task that invokes the
`pypto3-digest` skill ~30 min after collection, or in Claude Code chain it in your cron
job: `bash scripts/collect.sh && claude -p "/pypto3-digest"`. On laptops, cron only fires
while awake; a `systemd` user timer with `Persistent=true` catches missed runs.

## Output

See [`examples/summary.html`](examples/summary.html) for a sample (synthetic data). Each
theme is tagged *development* / *interface* / *design*, claims link to their commit/PR, and
a **References** section lists every source. The output contains only absolute `https://`
links — no local paths — so it's safe to share.

## License

MIT — see the [repo LICENSE](../../LICENSE).
