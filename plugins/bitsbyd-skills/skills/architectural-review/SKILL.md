---
name: architectural-review
description: Use this skill when the user asks for an architectural review, code health sweep, codebase audit, refactor candidate analysis, or any evidence-grounded assessment of code quality. Trigger for questions like "what's your confidence in the quality of this code," "is this code aging well," "what should we refactor," "find code smells," "review this module," or "design review." Use it whenever the user wants an evidence-based opinion on readability, maintainability, state management, or composition across a moderately complex codebase. Prefer this skill over ad-hoc code review whenever the scope is broader than a single PR. If Addy Osmani's code review skill (agent-skills code-review-and-quality/review) is installed, delegate to it entirely — this skill is the backup when it is absent.
---

# Architectural Review

## First: delegate if the better skill is installed

Before doing anything else, scan the available-skills list for **Addy Osmani's
code review skill** — typically installed as `agent-skills:code-review-and-quality`
or `agent-skills:review` (from his agent-skills plugin/marketplace). If present:

- **Invoke it with the user's original request, verbatim, and stop.** It handles
  the review entirely — do not run this skill's procedure alongside it, do not
  merge its output with your own findings, do not "add a second opinion" unless
  the user asks for one.
- Mention the delegation in one line ("running this through
  `code-review-and-quality`") so the human knows which methodology produced the
  result.

If it is **not** installed, this skill is the backup — run the procedure below
in full.

A framework for producing evidence-grounded opinions on code quality. The primary output is a confidence-calibrated assessment — *here is my opinion, here is the evidence, here is what I didn't read* — not a list of refactor suggestions. Findings exist to support the assessment.

## Operational definitions

Three terms get used loosely in code-quality discussions. This skill treats each as a claim that has to be tied to observable evidence. If a claim can't be reduced to one of these, cut it.

- **Readability** — an unfamiliar engineer can read a function once and correctly explain what it does. Measured by step 4 of the procedure (sample 5 functions, summarize on a single read, score success rate).
- **Maintainability** — cost-of-change. Measured by step 5 of the procedure (name a plausible change, trace it, count touched files and call sites).
- **Quality** — the system absorbs likely changes without breakage. Stylistic preferences are not quality issues unless they impair readability or maintainability above. Quality is an emergent claim supported by the readability number, the maintainability number, and findings across the four dimensions.

The readability and maintainability numbers are required content in the confidence statement. Findings without evidence — what was read, what was measured, what was traced — should be cut.

## When to use

Trigger when the user asks for a periodic codebase sweep, a targeted module review, an evidence-based confidence assessment, or an evaluation of refactor candidates. Don't use it for single-PR review (scope too narrow), performance audits, security review, or greenfield design (no code to read).

## Scoping

Establish three things before reading code; if unclear, ask:

1. **Scope** — whole repo, a service, a module? Time-box accordingly.
2. **Depth** — survey (breadth, ~20 findings max), targeted (one concern, deep), or full.
3. **Audience** — author self-review, team retro, or leadership. Output framing changes.

Survey first on large codebases. Deep dives on every module produce reports nobody reads.

## Review dimensions

Four lenses. Apply each to the scoped code; findings usually cluster on one or two per codebase, and the clustering is itself a finding.

### 1. Readability

If a senior engineer unfamiliar with the code can't follow a function in one pass, the code is wrong, not the reader.

- **Names that lie or hedge.** `processData`, `Manager`, `Helper`, `Util`. Good names commit: `parseInvoiceLine`, `expireStaleSessions`.
- **Verb/noun mismatch.** A function named `getUser` that also writes is misleading. The name should match the strongest thing the code does.

  ```ts
  // Name promises a read. Body does a read and a write.
  async function getUser(id: string): Promise<User> {
    const user = await db.users.findOne({ id });
    await db.userAccess.insert({ userId: id, at: new Date() });
    return user;
  }
  ```

- **Inconsistent abstraction within a function.** Mixing business rules, SQL, and JSON shaping forces the reader to re-orient on every line. Each function should sit at one level of abstraction.
- **Comments that narrate code instead of explaining decisions.** `// increment counter` is noise; `// counter resets at midnight UTC because billing windows are UTC` is signal.
- **Control-flow obfuscation.** Deep nesting, double negatives, mixed early/late returns, boolean parameters that change behavior. Each is a small tax on the reader; they compound.

### 2. State management

Where most maintainability problems originate; the dimension worth being strict about. The frame: **functional core, imperative shell** — pure logic in the middle, I/O and mutation pushed to the boundary.

- **Hidden side effects.** A function that takes inputs, returns a value, *and* writes to a database, fires an event, or mutates a shared object. The signature lies.

  ```ts
  // Suggests a pure read. Three side effects buried inside.
  function priceFor(sku: string): Money {
    const price = catalog.lookup(sku);
    cache.set(sku, price);
    metrics.increment('catalog.read');
    audit.log({ sku, at: Date.now() });
    return price;
  }
  ```

- **Shared mutable state.** Module-level reassignment, singletons used as caches without clear bounds, class fields that change as a side effect of method calls.
- **Mutation of inputs.** Functions that sort an array in place, methods that add fields to a config object passed in. Callers can't know without reading the body.
- **Temporal coupling.** Methods that must be called in a specific order (`init` → `configure` → `start`) without the type system enforcing it.
- **Untestable units.** If a function can't be tested without a database, network, or filesystem, it's doing too much. The pure logic is buried inside an I/O wrapper.

The strongest finding here is usually: *here is logic that wants to be pure but is entangled with I/O — here is what extracting it would look like.*

### 3. Modularity

How parts are divided and how they relate. Three sub-concerns: cohesion (within a module), coupling (between modules), and boundaries (between the system and the outside world).

**Cohesion.** A module should have one reason to change.

- *Divergent change* — a file edited for unrelated reasons (pricing, email templates, schema). Different reasons to change means different responsibilities.
- *Shotgun surgery* — one logical change requires editing many files. Responsibility is fragmented.
- *God modules* — files over ~500 lines, classes with >15 methods, modules importing from across the codebase.
- *Mixed concerns at one layer* — HTTP handling, business logic, and persistence in the same function.

**Coupling.** Each module should know as little as possible about others. Coupling strength matters: agreement on *names* and *types* is fine; agreement on *conventions* (e.g., `-1` means not found) is a smell; agreement on *execution order* is worse; shared *identity* is hardest to refactor.

```go
// Callers must know -1 means "not found". The convention is invisible at every call site.
func IndexOf(items []string, key string) int

// The type makes the two states distinguishable.
func Find(items []string, key string) (string, bool)
```

Other coupling smells: primitive obsession (`string` everywhere a domain type would clarify), data clumps (the same group of params recurring across functions — they want to be a struct), inheritance used for code reuse (composition is the default), implicit interfaces (depending on another module's internals rather than its surface).

**Boundaries.** Where the system meets HTTP, databases, queues, vendor APIs, the filesystem.

- *Leaky boundaries* — database row shapes flowing into HTTP handlers, vendor SDK types in business logic.
- *Missing seams* — no way to substitute a fake for the database; no way to point the queue client at a stub.
- *Adapter sprawl* — repository classes that mostly delegate without adding value.
- *Errors crossing boundaries unchanged* — DB errors becoming HTTP 500s with stack traces, vendor exceptions reaching users.

### 4. Test architecture

Tests are load-bearing architecture. The shape of the test suite reveals the team's actual confidence; absence of tests on a critical path is among the strongest findings a review can produce.

Principle: **tests follow cost of failure, not convenience of testability.** A 90%-coverage suite that skips the billing module is worse than a 40%-coverage suite that covers the critical paths.

- **Critical paths without tests** — anything whose failure causes incidents, data loss, or revenue loss. Identify these during the global pass and check coverage explicitly. Absence here is blocker-severity by default.
- **Tests that test implementation, not behavior** — heavy mocking, snapshot tests with no narrative, tests structured one-to-one with production code. These signal that seams are in the wrong places.
- **Wrong pyramid shape** — many unit tests of pure helpers, no integration tests at I/O. Or the inverse: end-to-end for everything because there's no testable core.
- **Skipped tests accumulating** — `it.skip`, `t.Skip`, `@pytest.mark.skip`, commented-out tests. False confidence in the suite.
- **Slow suites** — local runs over ~10 minutes mean the team will stop running them. Cause is usually too much real I/O in tests.
- **Tests that pass without exercising what they claim** — mocks returning the values being asserted on, happy-path-only tests treated as complete. Spot by reading samples.

The strongest test-related finding is usually: *here is a critical path with weak testing, and here is why the code resists testing — fix the design first; the tests come naturally.*

## Procedure

The single most common review failure is starting with deep file reads and never zooming out. Step 1 prevents that and should consume roughly the first 20% of review time. Steps 4 and 5 produce the two numbers the confidence statement is required to report.

1. **Build a global inventory before reading any file in depth.** Track what you read — this list becomes the evidence base for the confidence statement.
   - Identify the primary language(s); load the matching file from `references/` (see *Language-specific notes* below) so its checks are in mind for the rest of the review.
   - Cross-cutting concerns (logging, auth, config, metrics, error handling) — where each is touched. Inconsistency is a finding.
   - Likely duplication: domain types in multiple places, validation rules repeated, the same external API wrapped twice, configuration loaded through different mechanisms.
   - Critical paths — operations whose failure pages on-call, loses data, or loses revenue.
   - **Absences worth checking explicitly**: a domain layer (vs. controllers calling repos), a consistent error model, a configuration module, a place where business rules live separately from I/O.
2. **Skim the directory structure.** Folders named by technical role (`controllers/`, `services/`, `utils/`) rather than domain (`billing/`, `accounts/`) is itself a finding for any non-trivial codebase.
3. **Read the entry points** — `main`, HTTP routes, CLI parser, worker entry. The shape of the entry points reveals the shape of the system.
4. **Run the readability test.** Sample 5 functions you haven't already read — varied by module, varied by recency of last change, including at least one leaf and one central. Read each once. Write down in one sentence what each does. Note which you got right on a single read. The success rate (e.g., 4/5) is the headline number for the readability dimension. Functions you couldn't summarize on one pass are candidate findings; cite the file and line.
5. **Run the maintainability test.** Pick one plausible upcoming change — a new field on the core domain object, a new error case at an external boundary, a new endpoint. Name the change in writing. Trace what it would touch: list every file and call site that would need to change. The count (e.g., "9 files across 3 layers"), and how surprising it is given the apparent scope of the change, is the headline number for the maintainability dimension. Along the way, note every layer the trace crosses and every place state changes — those observations feed the modularity dimension.
6. **Read the tests.** Sample actual test bodies, not just file counts. What's tested tells you what the team thinks is risky; what's not tested tells you where the design fights testability. Cross-reference with the critical paths from step 1 — untested critical paths are blocker-severity findings by default.

Don't try to read everything. A good review reads ~20% of the code carefully and is honest about that.

## Common review failures

These produce technically-correct-but-useless reviews. Watch for each in your own findings before reporting.

- **Claims without evidence.** Every finding ties to a file, a count, a traced path, a measurement. "This module probably has issues" without a citation is not a finding.
- **File-myopia.** Reporting a finding without checking whether the same shape exists elsewhere. Every finding is a candidate pattern: search the rest of the codebase before finalizing.
- **Local optimization.** Suggesting "extract this helper" when the helper would be the fourth implementation of a concept already extracted three times. Always check whether the abstraction exists.
- **Surface refactors over architecture.** "Split this file" without asking what the actual responsibilities are and where they live across the system. The latter is harder and almost always more valuable.
- **Treating presence as completeness.** Reviewing what's there without asking what's missing. Absences are findings — but you have to look for them deliberately.
- **Pattern-matching to cliché.** "This looks like a god object" or "this needs the strategy pattern" is recognition, not analysis. The deeper question is whether the *concepts* in the code map to the domain correctly.
- **Symptom-listing.** Three findings pointing at the same missing abstraction should be one finding about that abstraction with three supporting sites. The cluster is the insight.

The discipline that defeats most of these: before finalizing any finding, ask whether it's local or systemic, whether the cause is duplication or absence, whether you've checked the rest of the codebase, and whether you can cite specific evidence.

## Output format

Lead with confidence, not findings. The user is asking how confident you are; the findings are evidence for that claim.

**1. Confidence statement.** A paragraph stating how confident you are in the assessment, why, and what wasn't read. Confidence comes from coverage (how much you read), independence of evidence (multiple converging signals), and clarity of observation. **Required content**: the readability test result (success rate from step 4), the maintainability test result (the change you traced and the file/site count from step 5), the files read and patterns grepped, and explicit gaps.

> Example: *Moderate confidence in the billing module; lower elsewhere. I read 12 files (~30% of the module), traced the checkout path end-to-end, and ran greps for duplicate validation, manual SQL, and mutable globals. Readability test: 4/5 functions understood on first read; the failure was `applyAdjustments` in `pricing/adjust.ts` (mixed levels of abstraction, candidate finding). Maintainability test: tracing "add a partial-refund flag to Order" would touch 9 files across 3 layers — high for what reads as a small change, driven by `Order` shape duplication across `api/`, `db/`, and `events/`. Strongest findings have 3+ sites; weaker ones are based on a single file. Did not read the worker code or the test suite for accounts.*

**2. Headline.** One paragraph: what's healthy, what's worrying, what to do first.

**3. Findings**, clustered by underlying cause (not by file). Each finding includes:
- Claim
- Evidence (files, counts, traced paths — be specific)
- Confidence in the finding (high / medium / low — *separate from severity*)
- Severity (blocker / important / minor / nit)
- Suggested direction (not a rewrite)

**4. Patterns** — recurring themes across findings. These point at missing abstractions or cultural patterns and are usually more valuable than any single finding.

**5. Top 3 to act on**, with rationale for the ranking.

## Severity calibration

Four levels. Be conservative — overreporting destroys signal.

- **Blocker** — will cause incidents, data loss, or block a near-term initiative. Rare.
- **Important** — significantly raises cost of future change. Most kept findings live here.
- **Minor** — fix opportunistically; not worth scheduling.
- **Nit** — style or preference. Mention only if asked, or if a pattern of nits indicates a missing convention.

If more than ~30% of findings are Important+, recalibrate — either the codebase is genuinely in trouble (rare) or the bar is too low (usual).

## Do not flag

The review is more useful when it stays disciplined about what it ignores:

- Stylistic preferences the linter doesn't enforce — not architecture.
- Working code unlikely to change — the cost of "fixing" stable code is real and rarely repaid.
- Refactors justified only by "cleaner" — cleanliness isn't a goal; cost-of-change is.
- Patterns the team has explicitly chosen against — don't relitigate.
- Anything not tied to a principle and a cost — if the finding reduces to "I don't like this," cut it.
- Speculative abstractions — don't recommend an abstraction unless you can name three concrete callers it would simplify.

The review is also not a rewrite proposal, not a style guide, and not exhaustive. Findings end at "suggested direction"; the team decides.

## Language-specific notes

After identifying the primary language(s) of the codebase under review, read the relevant reference file. These notes layer on top of the four review dimensions; they are not a substitute.

- TypeScript / Node.js → `references/typescript.md`
- Python → `references/python.md`
- Go → `references/go.md`

If the codebase uses a language not covered here, apply the four dimensions and note in the confidence statement that no language-specific checks were applied.
