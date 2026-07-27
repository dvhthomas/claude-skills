# Adopting compounding records in a repo that has none

Read this when step 0 of the skill found no home for the kind of record you have.
Create only the home this change needs — a directory with one record beats three
empty conventions.

## 1. Create the home and its index

| Kind | Directory | Index | Template |
|---|---|---|---|
| decisions | `docs/adr/` | `docs/adr/README.md` | [../templates/adr-index.md](../templates/adr-index.md) |
| findings | `docs/knowledge/` | `docs/knowledge/README.md` | [../templates/knowledge-index.md](../templates/knowledge-index.md) |

The index is not decoration. It is the retrieval surface: agents scan its trigger
column instead of listing the directory, so a record missing from the index is a
record nobody finds.

## 2. Point the agent instructions file at them

Add pointers — not content — to `AGENTS.md` / `CLAUDE.md`, two lines at most:

```markdown
- Decisions live in [docs/adr/](docs/adr/README.md) — dated, immutable, cited by slug.
- Findings live in [docs/knowledge/](docs/knowledge/README.md) — scan the index
  when planning a change; grep `symptoms:` when stuck.
```

Anything longer belongs in the indexes, which cost nothing until someone opens
them. This file is loaded into every session.

## 3. Add the shape tests

Without enforcement, the convention decays about six records in: undated ADRs,
notes with no `verified_by`, records absent from the index, dead citations. Write
these as tests in whatever runner the repo already uses — no new dependency, and
no value in a bespoke framework:

1. **Filename shape.** Every `docs/adr/*.md` except `README.md` matches
   `YYYY-MM-DD-[a-z0-9-]+\.md`; every `docs/knowledge/*.md` except `README.md`
   matches `[a-z0-9-]+\.md` and does *not* start with a date.
2. **Required front matter.** ADRs carry `status` and `date`; notes carry `title`,
   `status`, `updated`, non-empty `applies_to`, `symptoms`, and `verified_by`.
3. **Length cap.** Notes are at most 60 lines.
4. **Index honesty.** Every record file appears as a row in its index, and every
   row links to a file that exists.
5. **Citations resolve.** Every `docs/adr/...` and `docs/knowledge/...` path cited
   anywhere in the repo — prose, code comments, tests — points at a real file.
   This is the check that makes slugs safe to cite.

Test 5 is the one people skip and the one that pays: it is what makes renaming a
record a loud failure instead of a silent broken reference.

## 4. Optionally, gate the merge

[../scripts/lint-compound.sh](../scripts/lint-compound.sh) fails unless a commit
message on the branch declares `compound: <path>` (a record in this diff) or
`compound: none — <reason>`. Copy it to `scripts/ci/lint-compound.sh`, make it
executable, and run it in CI on pull requests:

```yaml
- name: compound declaration
  env:
    BASE_REF: origin/${{ github.base_ref }}
    COMPOUND_PATHS: "src/ lib/"   # what counts as substantive in THIS repo
  run: |
    git fetch --no-tags --depth=50 origin "${{ github.base_ref }}"
    scripts/ci/lint-compound.sh
```

Set `COMPOUND_PATHS` to the code whose change could plausibly have taught you
something. Leaving it unset falls back to an exempt-list (docs, tests, CI, skills,
markdown are exempt, everything else counts), which is a fine starting point but
widens silently whenever someone adds a top-level directory.

Two things to know before turning this on:

- **The declaration must be judged, not typed.** The gate can only check that a
  line exists and that its paths are real. `none — nothing to record` passes the
  regex and defeats the purpose; the honesty is the reviewer's job.
- **CI goes green twice.** Pushing the record re-triggers the workflow, and the
  shape tests then run against the new files. Merge on the second green.

## 5. Backfill nothing

Do not mine the repo's history for records at adoption time. Batch-written
records have no receipts, no forcing situation, and nobody to ask — they are the
narrative documents this skill exists to avoid. Start with this change's record,
and let the set grow from real events.
