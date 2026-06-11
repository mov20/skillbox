---
name: pypto3-digest
description: >-
  Generate a weekly git-activity digest across a set of repositories. Reads the
  git logs that the local collector wrote and produces a DATA-DRIVEN analysis
  (themes, what's progressing, notable/risky changes, what's stalled) where every
  statement is backed by a clickable GitHub commit/PR link, plus a References
  section, as a fully portable summary.html + summary.md. Use when the user asks
  to run the weekly digest, refresh the activity summary, or analyse this week's
  repo activity.
---

# Weekly repo activity digest

Produces a DATA-DRIVEN ANALYSIS, not a commit list. It only READS git logs the
local collector already wrote — it does NOT run git or clone anything.

## Core rules (non-negotiable)
1. **Every statement is evidence-backed.** Each claim carries at least one inline
   clickable link to the specific commit or PR that proves it. No unsupported claims.
2. **End with a References section** listing every cited commit/PR, grouped by repo.
3. **Output is computer-agnostic / portable.** Users email and open these files on
   other machines, so:
   - Use ONLY absolute `https://…` URLs. Never write a local path (no `raw/`, no
     home paths, no folder names) anywhere in the output.
   - `summary.html` is fully self-contained: inline CSS only, no external
     scripts/fonts/images. All links `target="_blank" rel="noopener"`.

## Step 0 — Resolve the data folder
Find the base directory where the collector writes (call it DIGEST_HOME):
- If the environment variable `DIGEST_HOME` is set, use it.
- Else read `DIGEST_HOME=` from `digest.config` (in the project root, or
  `~/.config/pypto3-digest/digest.config`).
- Else default to `~/pypto3-digest-data`.
If you cannot read that folder from this session, ask the user to grant access to it.

## Step 1 — Find this week's folder
Under DIGEST_HOME, dated subfolders are named `DD-MM-YYYY`. Pick today's; if missing
or it has no `raw/`, pick the most recent dated folder that has a `raw/`. Call it
WEEK_DIR. (WEEK_DIR is internal — never name it in the output.)

## Step 2 — Read inputs and build the link base
From `WEEK_DIR/raw/`:
- `_facts.md` — per-repo commit/file/insertion/deletion counts (for the table).
- `00-ecosystem.md` — present only if the user configured one. If present, use it to
  separate INTERFACE/design changes (changes to documented contracts, shared headers,
  public APIs, cross-repo version pins) from ordinary DEVELOPMENT.
- `<repo>.log` for each repo — the header has a `# URL: …` line and each commit shows
  its short hash and subject. Derive the repo web base by stripping a trailing `.git`
  (and converting `git@host:org/repo` → `https://host/org/repo` if it's an SSH URL).
  Then:
  - **Commit link** = `<base>/commit/<shorthash>`
  - **PR link** = `<base>/pull/<N>` when a subject contains `(#N)`.
- Check `raw/` for `*.clone-error.txt`; a repo that failed to collect is a Gap.
The repo set is whatever is present — do not assume a fixed number.

## Step 3 — Analyse (do NOT just list commits)
In order: (1) a facts table (repo, commits, files, +ins, −del, role); (2) "The week in
one read" — 4–6 sentences with key phrases hyperlinked to proof commits/PRs;
(3) "Cross-cutting themes" — 2–4 themes spanning repos, each tagged DEVELOPMENT,
INTERFACE, or DESIGN (only use the ecosystem doc if one exists; otherwise infer from
paths/subjects); every concrete claim links to a PR/commit; (4) "Notable & risky" —
reverts, hardware/timeout workarounds, build/CI instability, high-churn bugfix areas,
each linked; (5) "Stalled / gaps". Cite repo names, PR numbers, hashes; inline links
are mandatory.

## Step 4 — References section (end of document)
Group every cited item by repo as clickable links, e.g.
`[repo-one #42](https://github.com/your-org/repo-one/pull/42)`.

## Step 5 — Write two files into WEEK_DIR (overwrite if present)
- `summary.md` — clean Markdown, inline links + References, absolute URLs only.
- `summary.html` — self-contained HTML (inline CSS only). Header shows
  "N days to <DD Mon YYYY>" and "<X> repos · <total> commits". Tag themes visually.
  No local paths anywhere.

## Step 6 — Report back
Reply with: total commits, the 2–4 theme headlines, the top risk, and any repo that
failed to collect. A few sentences.
