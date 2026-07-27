# Where a sweep's findings go

A sweep generates three outputs and they have different lifetimes. Sending all
three to chat is the failure mode this file exists to prevent.

| Output | Lifetime | Sink |
|---|---|---|
| occurrences fixed in this change | permanent, attached to the diff | PR body, commit message, the closing comment on the issue |
| occurrences deferred | until someone does them | the project's work tracker, one item per occurrence |
| the mechanism | forever, until enforced | a mechanical check, plus a knowledge note (`compound` skill) |

## Detecting the tracker

Check in this order and stop at the first hit. **A tracker named in `AGENTS.md` /
`CLAUDE.md` wins over anything you detect** — those files often say which tracker
is canonical and explicitly forbid the alternatives.

### Beads (`bd`)

Signals: a `.beads/` directory, `bd` mentioned in the instructions file, a
`.beads/issues.jsonl` export.

Run `bd prime` first — it prints the project's workflow and the current command
surface. Do not guess flags from memory; `bd` has its own conventions per repo
profile, including whether an agent may close, commit, or sync. Typical loop:

```bash
bd prime                  # workflow context and exact command syntax
bd ready                  # what is already queued — check before adding duplicates
```

Then create one issue per deferred occurrence using the syntax `bd prime` gave
you, with the pattern name in the title. Beads is a local database synced through
git, so filing is cheap and reversible — no need to ask first. Do respect the
repo's profile on committing and syncing: in the conservative default, report the
commands rather than running `git push` or `bd dolt push` yourself.

Repos that use `bd` usually also say **do not** create markdown TODO lists or
memory files. Honour that; a second sink is a divergence, not a backup.

### GitHub Issues (`gh`)

Signals: `gh repo view` succeeds, `.github/ISSUE_TEMPLATE/` exists, the repo's
history references issue numbers.

```bash
gh issue list --search "<pattern keywords>"        # duplicates first
gh issue comment <n> --body-file <file>            # occurrences under an existing issue
gh issue create --title "..." --body-file <file>   # one per deferred occurrence
```

If `.github/ISSUE_TEMPLATE/` exists, fill its Pattern sweep block rather than
inventing a body shape. **Ask the user before creating a batch of issues** — show
the titles and bodies you intend to file. Issues in a public repo are public, and
unpicking a wrong batch is tedious.

When the sweep belongs to an issue that already exists, a comment beats a new
issue: it keeps the mechanism, the sweep command, and the occurrence list in one
thread.

### An external tracker (Linear, Jira, Asana, …)

Signals: a tracker MCP server among your tools, ticket keys in branch names or
commit messages (`ENG-1234`), a tracker link in the instructions file.

Same discipline: search for duplicates, one item per occurrence, pattern in the
title, sweep command in the body, link back to the source issue or PR. Confirm
with the user before creating items — these are shared, notify other people, and
often trigger automation.

### In-repo files

Signals: `TODO.md`, `docs/knowledge/`, `docs/adr/`, a `BACKLOG.md`.

Acceptable when the repo has no tracker. Keep the shape the file already uses, and
put the sweep command in the entry so it stays re-runnable. If the repo has the
`compound` skill's homes, the *mechanism* goes to `docs/knowledge/` as a note whose
`symptoms` field is the disguise you keep falling for — that is a different record
from the remaining work, and both can exist.

### Agent memory — last resort, and not a work tracker

`~/.claude/projects/*/memory/` is private to one user on one machine. It is a fine
place for "I keep making this mistake in this repo" and a bad place for work
someone else needs to pick up. Never let it be the only record of a deferred fix;
if that's all you have, say plainly that the list is not tracked anywhere shared,
and ask where it should go.

## No sink at all

Say so explicitly, put the full list in your reply, and propose the cheapest sink
that fits the repo — usually `gh issue create` where there's a GitHub remote, or a
`TODO.md` section where there isn't. Then let the user choose. Silence plus a chat
message is how a five-instance sweep becomes a one-instance fix.
