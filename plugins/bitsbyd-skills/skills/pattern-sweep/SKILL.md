---
name: pattern-sweep
description: Fix the PATTERN, not the instance. Use BEFORE closing any bug fix, and before adding a control, component, helper, query, or interaction that resembles something the codebase already has — the same defect almost always exists in a second file in a different disguise, and the same control usually exists in three hand-rolled variants. The skill makes you name the pattern as a mechanism, sweep for siblings with a command someone can re-run, fix or explicitly except every occurrence, and ship a mechanical check where one is possible. Trigger on "fix this bug", "is this happening anywhere else", "why does this keep coming back", "we fixed this already", "third time this has bitten us", "converge these variants", "before I close this", "/pattern-sweep". Also carries the issue templates and always-on rule that bake the habit into a new repo.
---

# Fix the pattern, not the instance

A bug report names one instance. The instance is evidence, not the scope. The
same defect almost always exists somewhere else in a different disguise, and the
same control usually exists in three hand-rolled variants — so a fix that closes
only the reported case leaves its siblings live and guarantees the report comes
back wearing a different costume.

Two moves make the difference: **state the defect as a mechanism**, and **sweep
with a command that can be re-run**. Everything below is in service of those.

## 0. Find the sink before you sweep

A sweep produces work you are not going to do in this change. Decide *where that
list lands* before you generate it — a list of five siblings reported only in chat
has lost four of them the moment the session ends. Detect the project's actual
sink first:

```bash
ls .beads 2>/dev/null && echo "beads"          # bd — run `bd prime` for its workflow
grep -rliE '\b(bd|beads)\b' AGENTS.md CLAUDE.md 2>/dev/null
gh repo view --json nameWithOwner 2>/dev/null  # GitHub Issues available
ls .github/ISSUE_TEMPLATE 2>/dev/null
ls TODO.md docs/knowledge 2>/dev/null          # in-repo sinks
```

Also check for a tracker MCP server (Linear, Jira, Asana) among your tools, and
for a tracker named in `AGENTS.md` / `CLAUDE.md` — the instructions file usually
states which one is canonical and forbids the others. Obey that statement over
your own preference; a repo that says "use `bd` for all task tracking, not
markdown TODO lists" means it.

Three different things come out of a sweep and they go to three different places:

| Output | Sink |
|---|---|
| occurrences you fix now | the artifact under review — PR body, commit message, the issue you're closing |
| occurrences deferred | the project's work tracker, one item each, pattern named in the title |
| the mechanism itself, so it can't recur | a mechanical check (step 4), plus a triggered record — a knowledge note via the `compound` skill |

If you find no sink at all, say so and propose one rather than defaulting to chat.
Details and per-tracker commands: [references/sinks.md](references/sinks.md).

## 1. Name the pattern — a mechanism, not a symptom

This is the step that does the work, and the step everyone skips. The symptom is
where you were standing; the mechanism is what will happen again.

| Symptom (useless for sweeping) | Mechanism (sweepable) |
|---|---|
| "the dial was mispositioned" | "a CSS-module class losing a specificity tie to a global `[data-*]` rule" |
| "the kebab menu overlapped" | "a trigger opening a panel anchored to itself" |
| "the total was wrong on the invoice page" | "a sum computed in the view instead of read from the aggregate" |
| "the test was flaky" | "an assertion racing an async write with no await point" |

Test your phrasing: **could someone who has never seen this bug use your sentence
to find the next one?** If not, you have written the symptom. Say the mechanism
out loud in terms of the two things that collide — the rule and the rule that
beats it, the caller and the assumption it makes, the data and the shape someone
expected.

For an improvement rather than a defect, name the *thing that exists in variants*:
"a trigger opening a panel anchored to it", not "the kebab menu".

## 2. Sweep — with a command, not with your memory

Write the search that finds every instance of the mechanism, run it, and **record
the command itself**. A sweep you can't re-run is an assertion; a sweep someone can
paste is a fact — and it is what a reviewer, or you in four months, will use to
check whether a new instance has crept in.

Sweep along the axis the mechanism actually travels:

- **The construct**: grep for the API, selector, hook, or pattern —
  `grep -rn "getServerSession(" src/`
- **The shape**, when names differ: search structure, not identifiers — a regex over
  the two colliding parts, or an AST/codemod query (`ast-grep`, `comby`, `semgrep`)
  when a regex would miss the disguise.
- **The call sites** of whatever was fixed: `git grep -n <symbol>` and read each
  one, because the disguise usually lives in a caller, not a copy.
- **History**: `git log -S"<construct>"` finds instances that were introduced
  together and will be forgotten together.
- **The data**, when the defect is in rows rather than code: the query that lists
  affected records, run before and after.

Beware the rubber-stamp sweep: a grep whose pattern is so specific that only the
known instance can match it proves nothing. If the sweep returns exactly one hit,
widen it once before believing it.

## 3. Fix or except — every occurrence, on the record

List every occurrence and mark each one:

- **fixed** — same change, applied here too;
- **exempt** — deliberately left alone, **with the reason** (different contract,
  scheduled for deletion, third-party file);
- **assess** — needs its own investigation, so file it in the sink from step 0
  **now**, with the pattern name in the title, before you forget the connection.

"None found" is a legitimate outcome — but only reported alongside the command
that found none.

For convergence work there is one more rule: **delete the superseded variants.**
An improvement applied to one call site while three others keep their own copy has
added a variant, not removed one.

## 4. Make the pattern un-repeatable

Where the mechanism can be caught mechanically, the check ships with the fix — an
enforced rule needs no memory, and it is the only thing that stops the fifth
instance arriving next quarter. In rough order of preference:

1. **Make it impossible**: a type, a constructor that can't be built wrong, a
   single shared component that owns the behaviour.
2. **Make it fail loudly**: an assertion, a runtime guard, a fail-closed default.
3. **Make it fail in CI**: a lint rule, a `grep`-based ratchet with a count that
   may only go down, a test asserting the shape.
4. **Write it down** only when none of the above is possible — and then as a
   triggered record, not a rule people must remember. (If the repo has the
   `compound` skill, route it there: a finding is a knowledge note, not an
   always-on rule.)

A ratchet is the cheap version and is often enough:

```bash
# Fails when a new hand-rolled variant appears. Lower the number, never raise it.
count=$(grep -rn "pattern-that-should-not-spread" src/ | wc -l | tr -d ' ')
[ "$count" -le 3 ] || { echo "::error::$count occurrences, budget is 3"; exit 1; }
```

Ratchets need one guard of their own: **plant a violation and confirm the check
goes red.** A guard that passes immediately and keeps passing is usually matching
nothing.

## 5. Write it to the sink, not the chat

Put the pattern, the sweep command, and the occurrence list in the artifact that
outlives the session — the issue, the PR description, the commit message — and file
the deferred occurrences as tracked work in the sink you found in step 0. The value
of a sweep is that the next person doesn't have to remember it existed.

Rules that keep the deferred list usable:

- **One item per occurrence**, not one item titled "fix the other four". Separate
  items can be claimed, closed, and counted; a bundle rots as a unit.
- **Name the pattern in every title** — `pattern: sum computed in the view (InvoiceRow)`
  — so the group is findable later even after the original issue closes.
- **Carry the sweep command into each item.** Whoever picks it up re-runs it rather
  than trusting a list that may be months old.
- **Link back** to the issue or PR where the pattern was named, so the mechanism and
  its evidence travel with the work.
- **Ask before filing on a public or shared tracker.** Show the user the list you
  intend to create — titles and bodies — and create them after they say go, using
  the host's approval affordance — in Claude Code, the `AskUserQuestion` tool;
  in other hosts, a structured question tool from your tool list if one exists,
  else a plain "reply yes to file these". A batch of issues is visible to
  other people, and a wrong batch is tedious to unpick. In a local sink (`bd`, a
  repo file) just do it and report what you wrote. Running non-interactively with
  no way to ask? File nothing shared — put the fully-drafted items in the PR body
  or report, marked as proposed, so a human can create them with one paste.

```markdown
**The pattern:** a CSS-module class losing a specificity tie to a global `[data-*]` rule.
**Swept by:** `grep -rln "data-" src/**/*.module.css` cross-checked against `globals.css` attribute rules.
**Occurrences:** `Dial.module.css` (fixed) · `Gauge.module.css` (fixed) · `LegacyChart.module.css` (exempt — deleted next sprint).
**Enforced by:** `tests/globalAttributeRules.test.ts`.
```

## Baking it into a repo

The habit survives on two things this skill can install for you: one always-on
line, and a required section in the issue and PR templates so the sweep is asked
for by the artifact rather than remembered by a person. See
[references/baking-it-in.md](references/baking-it-in.md) and the ready-to-copy
[templates/](templates/).

## When to skip

Genuinely one-off work: a first-of-its-kind integration, a typo in prose, a
config value that exists once. Say you're skipping it and why — "sweep skipped,
only call site" is a sentence, and it is what distinguishes a judgement from an
omission.
