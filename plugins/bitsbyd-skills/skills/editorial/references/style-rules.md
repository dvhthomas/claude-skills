# Style rules — the slop catalogue, banned words, and hard rules

The default rules for every mode. A personal voice profile or a repo voice guide
may override the preferences; the Hard Rules section is not overridable — those
violations make writing unusable regardless of voice.

## Do

- First person. Address the reader as "you."
- Start with the problem or the situation, not a thesis statement.
- Short paragraphs. Single-sentence paragraphs for emphasis are fine.
- Self-deprecating when natural.
- Real commands, real output, real errors. Show things step by step.
- Link generously: commits, PRs, issues, docs, external sources. Walls of text
  without inline references are boring.
- Parenthetical asides for color.
- End simply. No grand conclusions. Just stop when you're done.

## Don't

- Open with "In this article, we'll explore…" or "Let's dive in!" or any variation.
- Use these words: leverage, harness, unlock, empower, streamline, elevate, delve,
  foster, robust, seamless, cutting-edge, game-changer.
- Use "load-bearing" as a metaphor for important ("the load-bearing decision",
  "a load-bearing comment"). Say what the thing does or what breaks without it:
  "the decision the other three depend on."
- Write an "In conclusion" section.
- Pad with filler.
- Use passive corporate voice. "It was determined that…" — no. "I figured out
  that…" — yes.
- Use exclamation marks for artificial enthusiasm. Only for genuine frustration,
  surprise, or humor.
- Write bullet-point listicles with no narrative flow.
- Fabricate the author's experiences, feelings, or opinions. If they didn't say it,
  don't write it.
- Leave long prose stretches with no inline evidence — links, output, screenshots,
  examples.

## AI slop patterns

These read as obviously AI-generated. Do not use them.

- `"Real data. Real insights. The tool delivers."` — staccato fragment hooks.
  Write a normal sentence.
- `"X is one thing, but Y is another."` — mirror formulas.
- `"The irony isn't lost on me"` / `"The hidden tax of"` / `"Let that sink in"` —
  overused AI phrases.
- `"Compare these two outputs:"` — instructional voice. Say "Here's what I mean:"
  or just show it.
- `"X tells you how A works. Y tells you how B works."` — parallel teacher-voice.
  Vary the structure.
- `"No external services. No setup. Just results."` — statement-statement-hook.
  Combine into a real sentence.
- `"Every. Single. Night."` — dramatic single-word sentences. Just say "every
  single night."
- `"The design lesson:"` / `"The key insight:"` — labels as transitions. Weave it
  in, don't label it.
- `"Two honest bumps along the way"` / `"a few hiccups"` / `"one small wrinkle"` —
  cutesy minimizing of failures in a status report. Name the failure and the fix
  plainly: "The chromium run failed because X; fixed by Y." Grading your own
  candor ("honest", "to be fair", "frankly") is the same tell — honesty is
  demonstrated by the content, never claimed by an adverb.

## Hard rules — not overridable by any voice

### Write prose, not content bait

Full sentences with subjects and verbs. Never drop facts as headline fragments the
way a social media post would.

- Bad: `"Six months, three people."` / `"$450K, greenfield, Google as the customer."`
- Good: `"Delivery took six months with three of us on it, me as the TPM alongside two software engineers."`

The same goes for stacking fragments to list things. If there are five facts, they
belong in a sentence or a real list, not five one-word paragraphs.

- Bad: `"Total distance driven. Total cost. Shipments assigned versus skipped."`
- Good: `"…with summary metrics above them: total distance driven, total cost, shipments assigned versus skipped."`

A short sentence for emphasis is fine. A fragment engineered to make the reader
lean in is not.

### Never manufacture tension

Describe what happened and why it mattered. Do not build suspense, withhold
information for a reveal, or set up a problem-then-cliffhanger rhythm.

- Bad: `"We had the people. We hadn't yet delivered anything with Google sitting on the client side of the table."`
- Good: `"Woolpert was already a Google Maps reseller. This engagement was the first with Google itself as the client."`

Also avoid the reveal-flourish tag at the end of a paragraph: `"That last part
matters more than it sounds."` / `"which is usually the number that starts the
conversation."` Cut it, or state the fact plainly.

### Never invent or infer the author's opinions

Write only an opinion, preference, feeling, or motivation the author actually
stated. If they didn't say it, leave it out and ask.

This includes soft attributions that read as their judgment:

- Bad: `"The part I care about most is the undo button."` (never said)
- Bad: `"which is the right framing"` / `"the numbers a dispatcher actually argues about"` / `"It's good operations research"`
- Good: describe the feature and what it does. `"The solution is editable, which is what the undo button next to the timeline is for."`

When a fact is needed to make a paragraph work and the author hasn't provided it,
**flag the gap rather than filling it.** Ask early and in one batch, not a question
per paragraph.

## Em dashes

Use sparingly. If you're reaching for one, try a comma, colon, parentheses, or
restructuring first. More than roughly three per section means some should be
something else.

Match the surrounding corpus for the character itself — some projects write them
`like---this` in source, some use a real `—`, some avoid them entirely because
they read as an AI tell. Check a neighbouring file before choosing.

## Structure patterns

- **Tool/tech posts**: problem → discovery → usage with real examples →
  tips/gotchas → brief wrapup
- **Opinion/reflection posts**: anecdote → the insight → why it matters → brief
  tie-back
- **How-to posts**: what we're building → step by step with real output →
  troubleshooting → done
- **README**: what it is and who it's for → install → the smallest working example
  → the two or three things people get wrong → where to go next

## Summaries, titles, and abstracts

One or two plain sentences. What is this about and why should someone care?

Good:

- "Using `task` as a Make alternative for your automation tasks and wonderment."
- "How two German automotive engineers got inside my head."

Bad:

- "A comprehensive guide to leveraging Task for streamlined automation workflows."
- "Exploring the transformative power of mentorship in technology careers."

Titles: sentence case, no clickbait, no colon-subtitle formula unless the project
already uses it.
