# claude-skills

Personal Claude Code skills, packaged as a marketplace so they install in one
command and work in both the **Claude Code terminal** and **Claude Code desktop**.

All the skills ship as a single plugin, `bitsbyd-skills`. One install, one update, and
each skill still only loads when its trigger matches — so an unused skill costs a
line of description, not context.

The skills are host-agnostic: they're written for any agent that reads
`SKILL.md` files (Claude Code, Gemini, Codex, …). Interactive moments use the
host's native affordances — question blocks, multi-select option widgets — when
they exist, degrade to numbered lists with an explicit reply grammar when they
don't, and never stall a non-interactive run: choices land in the deliverable
instead.

## Install

Inside any Claude Code session (terminal or desktop), add the marketplace once:

```
/plugin marketplace add dvhthomas/claude-skills
```

Then install the plugin:

```
/plugin install bitsbyd-skills@claude-skills
```

In the desktop app you can also browse and toggle it from **Settings → Plugins**
after the marketplace has been added. Restart the session and the skills are
available as `bitsbyd-skills:<skill>`.

> Previously installed `architectural-review@claude-skills` or
> `prove-it@claude-skills`? Those are now skills inside `bitsbyd-skills`. Run
> `/plugin marketplace update claude-skills`, install `bitsbyd-skills`, then
> `/plugin uninstall architectural-review@claude-skills` and
> `/plugin uninstall prove-it@claude-skills`.

## Update

```
/plugin marketplace update claude-skills
```

## Uninstall

```
/plugin uninstall bitsbyd-skills@claude-skills
/plugin marketplace remove claude-skills
```

## The skills

### compound

Capture what a change decided or learned, routed by **retrieval cost** rather than
importance: decisions become dated ADRs, findings become knowledge notes whose
front matter is a trigger (`applies_to` while planning, `symptoms` while stuck),
and only a rule that every session needs earns a line in `AGENTS.md`/`CLAUDE.md`.
Prefers enforcement to prose — if a rule can be a CI gate or a test, write the
check and let the record explain why the gate exists. Ships templates, the
knowledge-note contract, an adoption guide for repos with no records yet, and a
portable CI gate that blocks a merge until a commit declares
`compound: <path>` or `compound: none — <reason>`.

Trigger: "capture what we learned", "record this decision", "should this be an
ADR", before merging anything substantive, after an incident.

[→ skills/compound](plugins/bitsbyd-skills/skills/compound)

### pattern-sweep

Fix the **pattern**, not the instance. The same defect usually exists in a second
file in a different disguise, and the same control usually exists in three
hand-rolled variants. Forces you to state the mechanism (not the symptom), sweep
with a command someone can re-run, mark every occurrence fixed/exempt/assess, ship
a mechanical check where one is possible — and write the deferred list to the
project's real sink (`bd`, GitHub Issues, a tracker MCP, an in-repo file), never to
chat. Ships the issue and PR templates that make the sweep a required field.

Trigger: "fix this bug", "is this happening anywhere else", "we fixed this
already", "converge these variants", before closing anything.

[→ skills/pattern-sweep](plugins/bitsbyd-skills/skills/pattern-sweep)

### editorial

De-AI-slopify writing and find — then keep — the author's voice. A named catalogue
of AI-slop patterns (staccato fragment hooks, mirror formulas,
labels-as-transitions), a banned-word list, and hard rules against content-bait
fragments, manufactured tension, and inventing the author's opinions. Maintains a
persistent **voice profile** at `~/.claude/editorial/voice.md` — personal
config, so it spans repos — and updates it from every accepted or rejected edit,
so the voice sharpens over time. Modes for de-slopping, drafting, editorial
review, and working on the voice itself; a repo's own voice guide still wins for
that repo's content.

Trigger: "de-slop this", "make this sound like me", "find my voice", "does this
sound AI-generated", "write a post about", or before publishing prose you drafted.

[→ skills/editorial](plugins/bitsbyd-skills/skills/editorial)

### architectural-review

Evidence-grounded architectural review of a codebase. Produces a
confidence-calibrated assessment of readability, maintainability, and quality,
with each claim tied back to specific code that was read or traced. If Addy
Osmani's code review skill is installed, this skill delegates to it entirely and
acts as the backup when it's absent.

Trigger: "review this codebase", "what should we refactor", "is this code aging
well", or any design review broader than a single PR.

[→ skills/architectural-review](plugins/bitsbyd-skills/skills/architectural-review)

### prove-it

Proves an interactive UI works by driving it at a human pace — small typos,
mis-clicks, hesitation included — through a real, live-watchable environment
(the native browser pane first), and producing a self-contained static evidence
site (the **Prove It** viewer) with stable permalinks. Doubles as a chaos monkey
for e2e suites: hole-poking mode reads the specs first, wanders the seams they
don't cover, and names the missing assertion in each finding (`suite_gap`).
Non-pass findings route to the project's work sink (bd, GitHub Issues, a
tracker) so they become tracked work. Stills always; video only when asked or
unwatched. Runs *after* tests pass — tests prove code correctness, this proves
the human experience.

Trigger: "prove to me that this is working", "show me it works", "act like a
chaos monkey on this app", "what do the e2e tests miss", or proactively after
finishing significant UI work.

[→ skills/prove-it](plugins/bitsbyd-skills/skills/prove-it)

## Repo layout

```
claude-skills/
├── .claude-plugin/marketplace.json     # the marketplace manifest
└── plugins/bitsbyd-skills/
    ├── .claude-plugin/plugin.json
    └── skills/
        ├── architectural-review/       # SKILL.md + references/
        ├── compound/                   # SKILL.md + references/ templates/ scripts/
        ├── pattern-sweep/              # SKILL.md + references/ templates/
        ├── editorial/                  # SKILL.md + references/
        └── prove-it/                   # SKILL.md + scripts/ templates/ docs/
```

## Adding a new skill

1. Put it at `plugins/bitsbyd-skills/skills/<skill-name>/SKILL.md`, with any supporting
   `references/`, `templates/`, or `scripts/` alongside it.
2. Write the front-matter `description:` as a list of triggers — it is the only
   part loaded into every session, and it is what decides whether the skill ever
   fires.
3. Add a section to this README.
4. Commit and push. Anyone subscribed runs
   `/plugin marketplace update claude-skills` to pick it up.

Adding a skill needs no change to `marketplace.json` — that is the payoff of the
single-plugin layout.

## License

MIT — see [LICENSE](LICENSE).
