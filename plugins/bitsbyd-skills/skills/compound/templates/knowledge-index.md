# Knowledge notes — things this system taught us the hard way

A knowledge note records **a fact about how this system actually behaves** that
cost someone real time to discover, so the next person pays for it once instead
of every time. Not a decision (that is an ADR) and not a rule (that is the agent
instructions file or a skill) — a *finding*.

The test: **"I lost an hour to this, and nothing in the repo would have warned
me."** If a test, a type, or a lint rule could enforce it instead, write the
enforcement.

Front matter is the interface: `applies_to` is matched while planning, `symptoms`
while stuck, and `verified_by` is mandatory. Full contract: the `compound` skill's
`references/knowledge-notes.md`.

## How to use these

1. **Planning a change**: scan the index for rows whose trigger overlaps what you
   are about to touch. Open only those.
2. **Stuck on a surprise**: `grep -A4 '^symptoms:' docs/knowledge/*.md`.
3. **Never bulk-read this directory.** If you are opening every note, the index
   rows are too vague — fix the rows.

## Index

| Lesson | Load it when… |
|---|---|
| [The claim, as the note states it](slug.md) | the condition under which this note would have saved you |
