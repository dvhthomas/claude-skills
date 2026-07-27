---
name: editorial
description: De-AI-slopify writing and find/keep the author's voice. Use whenever you write or edit prose a human will read as the author's own words — blog posts, READMEs, release notes, design docs, PR descriptions, newsletters. Maintains a persistent voice profile at ~/.claude/editorial/voice.md that spans repos and improves every time the author accepts or rejects an edit. Trigger on "de-slop this", "make this sound like me", "does this sound AI-generated", "find my voice", "update my voice profile", "write a post about", "draft the README", "edit this draft", "review my writing", "write me a skeleton article", "author a post", "/editorial". Also trigger PROACTIVELY as a self-check before committing or publishing any prose you drafted. Not for code comments or commit messages.
---

# Editorial

Writing that reads like a person wrote it — and specifically like *this* person
wrote it. Most drafts fail in two separable ways: the sentence shapes advertise
that a model produced them (slop), and the survivors sound like anyone (no
voice). This skill fixes both, and it **learns**: every session where the author
accepts or rejects an edit is evidence about their voice, and that evidence
outlives the session and the repo.

## Interaction — use the host's native affordances

This skill runs under different agents (Claude Code, Gemini, Codex, …) with
different interactive surfaces. Identify the host you are running in, then pick
the first tier that applies:

1. **The host's named widget.** Use the concrete affordance when you know it:

   | Host | Affordance |
   |---|---|
   | Claude Code | the `AskUserQuestion` tool — one question per decision, options with short labels and the detail in `description`; `multiSelect: true` for accept/reject sets |
   | Anything else | search your available tools for a structured question/choice tool (a schema taking a question plus options); use it the same way |

   Single-select for one-of questions (the register question), multi-select for
   accept/reject sets (review findings, skeleton keep/cut/merge). Respect the
   widget's limits — batch related items, keep labels short.
2. **Plain markdown.** No such tool in the list? A numbered list plus one
   question with an explicit reply grammar: *"Reply with the numbers to apply
   (e.g. `1 3 4`), `all`, or `none`."* Number items once, stably — if the author
   replies about "3", item 3 must still mean the same thing.
3. **Non-interactive** (CI, a pipeline, a fire-and-forget prompt). Never stall
   waiting for input: apply nothing that needs approval, and write the full
   choice list into the deliverable instead — a review report next to the file,
   or `[NEED]`/`<!-- REVIEW: -->` markers in it — so the author decides on their
   own time.

Whatever the tier, the substance must survive in the transcript or the artifact,
never only inside a widget: a finding is quoted text + problem + proposed fix
wherever it is displayed.

## Modes

Pick by what you were handed. All modes start with the voice ladder below.

| You were asked to… | Mode |
|---|---|
| clean up existing text ("de-slop", "make this sound like me", "does this sound AI?") | **De-slop** — the default when given text and no other instruction |
| write something new ("write me a…", "draft a…", "author a…", "skeleton article where I want to…") | **Draft** — interview once, skeleton first, then flesh out in the author's voice (below); a draft that needs de-slopping afterwards was drafted wrong |
| give editorial feedback ("review", "edit pass", "an editorial review of <file>") | **Review** — findings become an accept/reject checklist; apply only what's accepted (below) |
| work on the voice itself ("find my voice", "update my profile") | **Voice** — build or refine the profile directly, below |

## The voice ladder — resolve before writing a word

1. **The repo's own voice guide** (`voice-guide.md`, `STYLE.md`, a writing section
   in `AGENTS.md`/`CLAUDE.md`). Wins for that repo's content, including over the
   personal profile — a project may deliberately sound different from its author.
2. **The personal voice profile**: `~/.claude/editorial/voice.md`. Cross-repo,
   survives every session, and **highly structured** — read and write it ONLY per
   the schema, read algorithm, and update algorithm in
   [references/voice-profile.md](references/voice-profile.md): load the rule
   sections plus the matching surface, skip the log, and never regenerate the
   file from memory. It is the author's accumulated self, not a suggestion.
3. **The author's published writing** — two or three recent pieces from the same
   surface (`content/`, `docs/`, past release notes). Use to fill gaps the profile
   doesn't cover, and as raw material for building one.
4. **This skill's defaults** — the slop catalogue and hard rules in
   [references/style-rules.md](references/style-rules.md). These apply in every
   mode regardless of rung; a voice profile can *override* a default ("I actually
   like em dashes"), but silence means the defaults hold.

Say which rungs you used. If rung 2 is empty, offer once — not repeatedly — to
build the profile; it takes ten minutes and pays forever.

**Whole ladder empty** (no guide, no profile, no corpus to read)? Don't silently
default — ask ONE question about the target register before writing (a
single-select, via the interaction ladder):

> What voice should this have? — match examples I'll give you · casual/personal
> (blog, social) · professional-warm (Slack, team docs) · formal/business ·
> neutral documentation

In a non-interactive run, use neutral documentation register and say so in the
deliverable.

Use the answer for this piece, and offer to record it as the seed of the profile
(a `Surfaces` subsection for this kind of writing). One question, then write —
a register interview is not a voice interview.

## De-slop mode

1. Read the whole piece first. Then sweep with
   [references/style-rules.md](references/style-rules.md): banned words, the named
   slop patterns, fragment-bait, manufactured tension, invented opinions,
   em-dash density.
2. Rewrite each hit **in the author's voice**, not merely into neutral prose —
   de-slopped-to-generic is a second kind of slop. When the profile shows how the
   author would say it, say it that way.
3. Never alter facts, quotes, code, or claims while rewriting shape. If a sentence
   is slop *because* it asserts an opinion the author never stated, cut it or flag
   it — don't launder it into better prose.
4. Present changes so acceptance and rejection are visible (a diff, or quoted
   before/after pairs for the significant ones) — the visibility is what feeds
   the learning loop.

## Draft mode

Voice applies at generation time, not as a post-fact cleanup. "Write me a
skeleton article where I want to…" is the canonical invocation, and the shape of
that sentence is the shape of the workflow:

1. **Interview once, in one batch.** Theme and the one point the piece makes;
   surface and audience (selects the `Surfaces` rules and the register); the
   facts, opinions, and war stories the author owns; examples to emulate, if any;
   rough length. Don't drip questions across the session — ask what you need,
   then write.
2. **Skeleton first, prose second.** Produce: 2–3 title options, the section
   list with one line each on what that section does for the point, where
   evidence (links, output, screenshots) will sit, and an explicit
   `[NEED: …]` placeholder everywhere only the author can fill the gap —
   `[NEED: what made this hard, in your words]`, `[NEED: the actual error]`.
   Placeholders are the hard no-invented-facts rule made visible: a skeleton
   never papers over a missing fact with a plausible one.
3. **Confirm the skeleton before fleshing out.** Reordering sections costs
   nothing now and a rewrite later. Present keep/cut/merge per section via the
   interaction ladder.
4. **Flesh out one or two sections at a time**, in voice, keeping unfilled
   `[NEED]` markers verbatim in the text — never resolve one yourself. Iterate
   at section grain; each reaction feeds the learning loop.
5. **Run the step-back check** (below) when the last section lands, and sweep
   your own output per "Before you call it done". A `[NEED]` still standing at
   the end goes in the handoff list, not under the rug.

## Review mode

"Do an editorial review of <file>" means: findings the author can accept or
reject one by one — not an essay, and not silent edits.

1. Run the full pass in
   [references/editorial-review.md](references/editorial-review.md). Each finding
   is atomic — one problem, the quoted text, the proposed fix — so it can be
   accepted or rejected on its own.
2. Present findings as checkable choices, must-fix first, via the interaction
   ladder (label short: `§2 "the hidden tax of" — slop`; rewrite in the
   description or list body). Nits the author would obviously rather skim go in
   a summary line, not the checklist.
3. Apply exactly the accepted set to the file. No bonus edits along the way —
   an unaccepted improvement is a finding for the next round, not a stowaway.
4. Every rejection is learning-loop input: a rejected voice finding is a voice
   fact; a rejected clarity finding may reveal a taste rule. Fold them into the
   profile per the update algorithm.

## Voice mode

Build or refresh `~/.claude/editorial/voice.md`, structured per
[references/voice-profile.md](references/voice-profile.md).

- **Cold start**: gather 3–5 pieces the author says sound like them (links, files,
  or pasted). Extract what is *distinctive*, not what is good: sentence rhythm,
  how they open, how they stop, signature moves, self-deprecation, profanity
  level, what they never do. Ask the author to confirm each observation — the
  profile records their judgement, not your inference. Mark anything they haven't
  confirmed as `[inferred]`.
- **From a repo guide**: a good repo voice guide (rung 1) is seed material — copy
  the parts the author says are *them* rather than *the project* into the
  profile, and note the source.
- **Refresh**: append, don't rewrite. The profile carries dated entries so the
  author can see their own drift. Prune only entries the author disavows.

The profile lives in personal config, not a repo, deliberately: a voice spans
repos, and half its content ("I overuse X when tired") is nobody else's business.
If the author wants a public, per-project version, that is the repo voice guide —
offer to distill one from the profile, minus the private notes.

## Step back — the whole-piece check, repeated

Line edits can all pass while the piece fails. In De-slop and Draft modes, stop
at natural boundaries — after the first draft of a section, after a sweep, before
handing anything over — and reread the piece **start to finish as a reader**, not
as its editor. Five questions, held in your head, no report unless something
fails:

1. **Flow** — does each section earn the next, or do ideas jump?
2. **Coherence** — is it still making one point? Name the point in a sentence.
3. **Simpler** — what could be cut or merged with nothing lost? Cut it.
4. **Voice or neutrality** — does it sound like the author; or, if neutrality is
   the point (a spec, a changelog), is it *cleanly* neutral rather than
   half-flavored?
5. **Claims** — does every factual claim trace to a source or the author's own
   words, and every opinion to something the author actually said? The subtle
   failure is false attribution: a "fact" or judgement you invented wearing the
   author's byline. Flag those; never patch them silently.

Fix what fails, then continue. Don't re-litigate passes — the point is a
recurring glance at the whole, not a standing audit. The full, itemized version
of these checks is Review mode's
[references/editorial-review.md](references/editorial-review.md); load that file
only when actually reviewing.

## The learning loop — run it in every mode

At the end of any session where the author reacted to your prose — accepted an
edit, rejected one, rephrased your suggestion their own way — fold what you
learned into the profile:

- a rejection is a rule: record what they refused and, if stated, why;
- a rephrase is gold: record their version next to yours as a before/after pair;
- an acceptance of something you were unsure about confirms an `[inferred]` entry
  — promote it.

Write via the contract's update algorithm — re-read the file first, one
operation per reaction, promote `[inferred]` entries in place, one dated log
line per session. Ask before
the first write in a session ("want me to keep updating your voice profile as we
go?"); after a yes, keep folding in silently and mention it once at the end. If
they say no, don't ask again that session.

## Before you call it done — every mode

1. Sweep your own output against the slop catalogue and banned words in
   [references/style-rules.md](references/style-rules.md).
2. Re-read every sentence expressing a judgment: did the author actually say it?
3. State the piece in one sentence; if you can't, the structure is wrong.
4. Say what you assumed, what you couldn't verify, and which facts you still need
   from the author.
