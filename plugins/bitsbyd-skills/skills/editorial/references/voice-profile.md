# The voice profile — a structured form, not a document

`~/.claude/editorial/voice.md` is machine-maintained state that happens to be
readable. Treat it like a database with a schema, not like prose: every session
reads it the same way, writes it the same way, and a file that has drifted from
the schema gets repaired, never freestyled around. One file, personal config,
never in a repo.

## Schema — `voice-profile/1`

YAML front matter, then exactly these H2 sections, in this order. A section with
no entries still appears, empty — presence is part of the schema.

```markdown
---
schema: voice-profile/1
author: <name>
updated: YYYY-MM-DD            # bumped on every write
sources:                       # what the profile was built/refreshed from
  - "bitsby.me, 3 posts (2026-07-26)"
---

## Sound

## Never

## Overrides

## Pairs

## Surfaces

## Log
```

### Entry grammar

Every entry in `Sound`, `Never`, and `Overrides` is one bullet in this exact
shape:

```
- <the rule, one line, imperative or declarative> [confirmed|inferred] (YYYY-MM-DD)
```

- `[confirmed]` — the author explicitly agreed to this, or it was learned from
  their direct reaction (a rejection, a rephrase, a stated preference).
- `[inferred]` — you deduced it from their writing and they have not yet ruled on
  it. Inferred entries are hypotheses: apply them, but never quote one back to the
  author as *their* stated preference.
- The date is when the entry was added or last promoted — never today's date on a
  mere re-read.

`Pairs` entries are two lines, drafted-then-author, dated:

```
- Drafted: "This provides a significant performance improvement."
  Author: "It's about 40% faster, which you notice immediately." (2026-07-26)
```

`Surfaces` holds H3 subsections (`### PR descriptions`, `### Blog`, …) whose
bullets use the same entry grammar and override the general sections for that
surface only.

`Log` is one line per session, newest first:

```
- YYYY-MM-DD: <what was learned; entries added/promoted/retired; from what reaction>
```

### Section semantics and precedence

| Section | Holds | Precedence when rules collide |
|---|---|---|
| `Never` | absolute personal bans | highest — beats everything below |
| `Overrides` | where the author's taste beats the defaults in [style-rules.md](style-rules.md) | beats Sound and the defaults |
| `Sound` | what the writing is | beats the defaults' preferences |
| `Surfaces` | per-surface deltas | within its surface, beats the general section it shadows |
| `Pairs` | calibration examples | not rules; consult for phrasing |
| `Log` | audit trail | never consulted for rules — history only |

The skill's Hard Rules (fabrication, content-bait, manufactured tension) are not
overridable by any entry; an entry that tries goes back to the author with that
explanation rather than into effect.

## Read algorithm — start of any session that uses the profile

1. Read the file. Check `schema:`. `voice-profile/1` → proceed. Missing or
   unknown → **repair mode** (below); never silently reinterpret.
2. Load `Never`, `Overrides`, `Sound`, plus the one `Surfaces` subsection matching
   what you're writing (match by surface kind — a PR description, a blog post; no
   match → general sections only). Skim the 3–5 newest `Pairs` for calibration.
   **Do not load `Log`** — it is history, and reading it into working context is
   how the file blows the budget it exists to respect.
3. Apply precedence per the table. On a genuine contradiction between two
   confirmed entries, ask the author which stands; record the answer as a
   promotion of one and a retirement of the other.

## Update algorithm — end of any session with reactions

1. **Re-read the file first.** Another session may have written it since you
   loaded it; your in-memory copy is stale by default.
2. Convert each reaction to exactly one operation:
   - rejection of your text → add to `Never` or `Sound` as `[confirmed]`;
   - author's rephrase → add a `Pairs` entry (and a `Sound` rule only if it
     generalizes);
   - reaction matching an existing `[inferred]` entry → **promote in place**: flip
     the tag, update the date; do not add a duplicate;
   - contradiction of an existing entry → retire the old (move a one-line record
     of it into `Log`), add the new.
3. Dedupe before writing: if a new rule restates an existing entry, update that
   entry's date instead of appending.
4. Append one `Log` line at the top of `Log`. Bump `updated:`.
5. Write sections in schema order, entry grammar exact. **Append and amend only —
   never regenerate the file from memory**, which silently drops entries you
   didn't happen to load.

## Repair mode

A file that exists but doesn't parse (missing front matter, renamed sections,
free-text paragraphs) is still the author's data:

1. Never overwrite or "clean up" on your own.
2. Show the author what doesn't fit the schema and a proposed migration —
   free-text becomes tagged entries (all `[inferred]` unless they say otherwise,
   dated today and noted in `Log` as a migration).
3. Migrate only on their yes, preserving every line somewhere: an unclassifiable
   line goes under the section it appeared in, tagged `[inferred]`, rather than
   being dropped.
4. Unknown extra sections are preserved verbatim, below `Surfaces`, above `Log`.

## Size budget and distillation

The read set (`Never` + `Overrides` + `Sound` + one surface + 5 pairs) should
stay under ~60 lines; the whole file under ~150. When a write would cross the
budget, distill **with the author**: merge redundant rules (keeping the older
date), keep the 10–15 strongest pairs, compress `Log` older than three months to
one line per month. Distillation is the one permitted rewrite, and it ships as a
visible diff for approval.

## Privacy and portability

The profile may contain what the author wouldn't publish. Never copy it into a
repo, a PR, or any public artifact. Distilling a public repo voice guide from it
is fine — with the author, minus the private notes. It is a plain markdown file;
sync it between machines however the rest of `~/.claude` is synced.
