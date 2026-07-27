# The voice profile — `~/.claude/plain-prose/voice.md`

One file, personal config, never in a repo. It spans every project the author
writes in, and it grows a few lines at a time from real editing sessions rather
than being written once and rotting.

Create the directory if needed (`mkdir -p ~/.claude/plain-prose`). If the file
exists, **append and amend — never regenerate.** A regenerated profile destroys
the log that makes it trustworthy.

## Shape

```markdown
# Voice profile — <author name>

updated: YYYY-MM-DD
sources: <the pieces this was built from — links or titles, dated>

## Sound

<!-- What the writing IS, as short declarative rules the author has confirmed.
     Distinctive beats good: things a competent generic writer would NOT do. -->
- Conversational and direct; addresses the reader as "you".
- Opens with the situation, not a thesis.
- Self-deprecating asides, usually in parentheses.
- Ends abruptly, on purpose. No wrap-up paragraph.
- (inferred) Prefers "figure out" over "determine", "so" over "therefore".

## Never

<!-- The author's personal bans, beyond the skill's defaults. Each from a real
     rejection, with the date it was learned. -->
- Never "utilize", ever. (2026-07-26)
- No emoji in headings. (2026-07-26)

## Overrides

<!-- Where the author's taste beats the skill's defaults. Empty is normal. -->
- Em dashes are fine up to ~5 per section; writes them `like---this` in source.

## Before/after pairs

<!-- The single most useful section: the author's own rephrasings of drafted
     text. Three good pairs teach more than a page of rules. Keep the best
     10–15; retire pairs that later entries contradict. -->
- Drafted: "This provides a significant performance improvement."
  Author: "It's about 40% faster, which you notice immediately." (2026-07-26)

## Per-surface notes

<!-- Voice varies by surface. Only add a subsection when a real difference shows. -->
### PR descriptions
- Terse, bulleted, no humor.
### Blog
- Looser; asides and profanity allowed.

## Log

<!-- Two or three lines per session, dated, newest first. What was learned and
     from which reaction. This is the audit trail that lets the author prune. -->
- 2026-07-26: rejected "delve" replacement "dig into" too — prefers "get into". Confirmed abrupt endings (accepted 3/3).
```

## Rules for maintaining it

- **Confirmed beats inferred.** Anything the author hasn't explicitly agreed to is
  marked `(inferred)`. Promote on confirmation; delete on contradiction. Never
  present an inferred entry back to the author as their own stated preference.
- **Every entry is dated**, so drift is visible and the author can prune by era.
- **Rejections are the highest-value signal.** An accepted edit might be
  indifference; a rejection is always information.
- **Keep it under ~120 lines.** Past that, distill: merge redundant rules, keep
  the strongest before/after pairs, compress the log by month. Distilling is the
  one time rewriting is allowed — show the author the diff.
- **Privacy**: the profile may contain things the author wouldn't publish ("I
  overuse X", drafts of unshipped writing). Never copy it into a repo, a PR, or a
  public artifact. Distilling a public repo voice guide from it is fine — with the
  author, minus the private notes.
- **Portability**: it's a plain markdown file; the author can sync it between
  machines however they sync the rest of `~/.claude`.
