# Baking the sweep into a repo

A skill only fires when something reminds an agent it exists. The sweep habit
survives because two cheap artifacts ask for it every time, whether or not anyone
remembers this skill:

1. **One always-on line** in the agent instructions file, so the rule is in context
   in every session.
2. **A required section** in the issue and PR templates, so the artifact asks the
   question and a blank answer is visible in review.

Install both when you set up a project. Neither is worth arguing about later; both
take two minutes now.

## 1. The always-on line

Add one line — a clause of danger plus where the detail lives — to `AGENTS.md` /
`CLAUDE.md`:

```markdown
- Fix the PATTERN, not the instance — the same bug usually exists in a second file
  in a different disguise, and the same control usually exists in three hand-rolled
  variants. Sweep before closing, and name the sweep in the issue so nobody has to
  remember it later (`pattern-sweep` skill, `.github/ISSUE_TEMPLATE`).
```

Resist expanding it. That file is loaded into every session, so the line is an
index entry, not the lesson; the skill and the templates carry the detail.

## 2. The issue templates

Copy [../templates/issue-bug.md](../templates/issue-bug.md) and
[../templates/issue-feature.md](../templates/issue-feature.md) into
`.github/ISSUE_TEMPLATE/`. Both carry a **Pattern sweep — REQUIRED** block with
three prompts that are hard to fake:

- *The pattern is* — forces the mechanism instead of the symptom.
- *Swept by* — forces a command someone else can re-run.
- *Other instances* — forces an explicit list, including "none".

The acceptance checklist then makes "the reported instance is fixed" insufficient
on its own.

Two separate templates, deliberately: bugs sweep for **the same defect in a
different disguise**, improvements sweep for **the same thing in several
hand-rolled variants**. Same discipline, different question, and a single merged
template gets half-answered.

## 3. The PR block

Copy [../templates/pull_request_template.md](../templates/pull_request_template.md)
to `.github/`, or paste the block into an existing template. It is where the sweep
becomes reviewable: the reviewer's job is to check that the sweep command is real
and that the exemptions have reasons.

## 4. Enforcement, if you want it

Templates prompt; they don't enforce. If the habit still slips, gate it — the same
shape as any commit-message gate:

```bash
# Fails unless a commit message on the branch carries a sweep declaration.
git log --format=%B "$BASE_REF..HEAD" | grep -qiE '^[[:space:]]*sweep:' || {
  echo "::error::No 'sweep:' declaration. Name the pattern and the command, or 'sweep: none — <reason>'."
  exit 1
}
```

Know what this buys: a gate can only check that a line exists. `sweep: none —
one-off` passes the regex. The honesty stays a review judgement, which is why the
template prompts matter more than the gate.

## 5. Where the pattern goes when it recurs anyway

A pattern that shows up a third time after being swept is not a sweep failure —
it is a missing mechanical check (step 4 of the skill). Record the *mechanism* as a
triggered record rather than a rule anyone must remember: with the `compound`
skill, that is a knowledge note whose `symptoms` field is the disguise you keep
falling for.
