---
status: accepted            # accepted | superseded
date: YYYY-MM-DD
supersedes: ""              # optional slug of the record this replaces
superseded-by: ""           # filled in later, by the reversing ADR
extends: ""                 # optional slug this record adds to, without reversing
extended-by: ""             # filled in later, by the extending ADR
tags: []
---

# Imperative title of the decision

**Context.** 2–4 sentences: the forcing situation, with the incident or receipt
that made the question live. Not background — the reason a choice had to be made.

**Decision.** What we do now, stated as a rule someone could follow or violate.

**Alternatives rejected.** Each with the one reason that killed it. An ADR with no
rejected alternatives recorded a preference, not a decision.

**Consequences.** What this commits us to; what it deliberately gives up.

**Receipts.** Commits, PRs, incidents. Rebase rewrites SHAs — if you rebase after
writing these, fix them; a receipt pointing at a commit that no longer exists is
worse than none.
