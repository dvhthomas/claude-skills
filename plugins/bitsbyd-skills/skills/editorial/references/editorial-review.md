# Editorial review pass

A thorough review of a piece before it goes out — a second pair of eyes, not a
proofread. Run this when the user asks for a review or an edit pass, and before
publishing anything you drafted yourself.

Input: the path to the piece. Read the whole thing once before flagging anything;
half the findings from a first-paragraph-first review evaporate by the end.

## What to check

### Purpose and structure

- Can you state what this piece is about in one sentence? If not, it isn't clear
  enough. The title and summary should pass that test on their own.
- Does the opening make the purpose obvious within the first two paragraphs?
- Does the reader learn *why they should care* early?
- Is there a logical flow section to section, or do ideas jump around?
- Does anything feel like it's in the wrong place?
- Does it just… end? Or does it land somewhere?

### Assumptions and gaps

- What does this assume the reader already knows? Is that reasonable for the
  audience?
- Are there leaps in logic where the reader needs a bridge?
- Are claims backed by evidence — links, data, examples, real output?
- If you deleted every code block and link, would the prose still make a specific
  point, or collapse into hand-waving?

### Clarity

- Flag any sentence you had to read twice.
- Flag jargon or acronyms used without context.
- Flag paragraphs doing too much (split them).
- Flag sections that say the same thing twice in different words.

### Tone and voice

Run the full checklist from [style-rules.md](style-rules.md), plus the voice
profile / repo voice guide if one resolved:

- banned-word scan
- AI-slop pattern scan
- em-dash count (more than roughly three per section is too many)
- staccato fragment patterns
- manufactured tension, reveal-flourish tags
- fabricated experiences or opinions

Then the question the checklist can't answer: does it sound like a person wrote
it? (Whether it sounds like *this* person is the voice audit below.)

### Grammar and mechanics

Spelling, awkward phrasing, subject-verb agreement, dangling modifiers, comma
splices, consistent tense.

### Links, figures, and facts

- Do all links point somewhere real? Check them if you can.
- Are inline references spread through the piece, or are there long unsupported
  stretches?
- Are images and figures referenced correctly, with descriptive alt text?

### Claims and attribution — audit every one

Walk the piece claim by claim. Each factual claim traces to exactly one of:

1. the author's own words (they told you, or their prior writing says it);
2. a source the reader can follow — linked, not vaguely gestured at;
3. nothing — in which case it is a **gap to flag, not to fill**.

Then the harder pass: opinions and judgements. Any sentence that expresses taste,
priority, feeling, or assessment must trace to something the author actually said.
The most damaging review miss is **false attribution** — a plausible "fact" or
opinion an LLM invented that now wears the author's byline. Treat every unsourced
judgement as invented until shown otherwise, and list them individually in the
findings; never soften one into better prose and move on.

### Voice — or deliberate neutrality

Decide which the piece is aiming for; they are audited differently. If it should
carry the author's voice: does their personality come through, and does it match
the voice profile or repo guide? If neutrality is the point (a spec, a changelog,
API docs): is it *cleanly* neutral — no stray enthusiasm, no half-flavored
asides — rather than a generic blend of the two?

## Output

Group findings by severity:

1. **Must fix** — the reader will be confused, misled, or lost.
2. **Should fix** — noticeably improves clarity or quality.
3. **Nit** — minor polish, author's discretion.

For each finding, quote the specific text and suggest a fix. Don't say "this
section is unclear" — say what is unclear and why.

Then one paragraph of overall assessment: does this piece accomplish what it set
out to do? Close with the facts you still need from the author, if any.
