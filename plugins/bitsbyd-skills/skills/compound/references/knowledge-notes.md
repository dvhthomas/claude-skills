# Knowledge notes — the full contract

A knowledge note records **a fact about how this system actually behaves** that
cost someone real time to discover, so the next person pays for it once instead
of every time. Not a decision (that is an ADR) and not a rule (that is the agent
instructions file or a skill) — a *finding*.

The test: **"I lost an hour to this, and nothing in the repo would have warned
me."** If a test, a type, or a lint rule could enforce it instead, write the
enforcement — an enforced fact needs no note.

## Front matter is the interface, the body is the payload

These notes exist to be **absent from context until they earn their way in**. The
agent instructions file is loaded into every session, so every line there taxes
every session forever; a knowledge note costs nothing until someone matches it.
That asymmetry is the entire design, and it only works if a reader can decide
*whether to read a note without reading it*.

So the front matter carries the two retrieval keys, and nothing decorative:

```yaml
---
title: The lesson itself, stated as a claim you could act on
status: current                      # current | superseded | retired
updated: 2026-07-22                  # living document — the reader's staleness signal
applies_to:                          # WHAT YOU ARE ABOUT TO TOUCH — matched while planning
  - src/**/*.module.css
symptoms:                            # WHAT YOU ARE SEEING — matched while stuck
  - element has the right classes but renders in the wrong place
verified_by: tests/usability.spec.ts "the dial reports the SEARCH"; PR #20
---
```

- **`applies_to` and `symptoms` are triggers, not topics.** A tag like `css` is
  useless for retrieval, because nobody goes looking for "a note about CSS" —
  they are editing a file, or staring at a symptom. Write the condition under
  which this note would have saved you.
- **`verified_by` is mandatory.** A finding with no receipt is folklore, and
  folklore is exactly what these replace.
- **`updated` plus `status`, because docs state their status or they lie.** A note
  whose subject was fixed upstream becomes `retired` — not deleted, because "we
  used to have to do X, and no longer do" is itself worth knowing.

## How to use them

1. **Planning a change**: scan the index for rows whose trigger overlaps what you
   are about to touch. Open only those.
2. **Stuck on a surprise**: grep the symptom blocks —
   `grep -A4 '^symptoms:' docs/knowledge/*.md`.
3. **Never bulk-read the directory.** If you find yourself opening every note, the
   index rows are too vague — fix the rows.

## Notes vs. ADRs: living vs. immutable

|  | ADR | Knowledge note |
|---|---|---|
| Records | a decision, with alternatives rejected | a finding about how things behave |
| Filename | `YYYY-MM-DD-slug.md` — dated | `slug.md` — **never dated** |
| Changes | never; a reversal is a NEW record | edited in place as understanding improves |
| Identity | the slug, cited by prose forever | the slug |

The date prefix is the visible marker of that difference: an ADR is a historical
act and carries the day it happened; a note is current understanding and carries
`updated:` instead.

## Length

Under 60 lines. Past a screen it is a document, and documents rot. If a note
wants to be longer, it is usually two notes with different triggers, or it is
prose that belongs in a real doc with a note pointing at it.
