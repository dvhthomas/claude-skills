# claude-skills

Personal Claude Code skills, packaged as a marketplace so they install in one command and work in both the **Claude Code terminal** and **Claude Code desktop**.

Each skill is published as its own plugin inside this marketplace, so you can install only the ones you want and update them independently.

## Install

Inside any Claude Code session (terminal or desktop), add the marketplace once:

```
/plugin marketplace add dvhthomas/claude-skills
```

Then install whichever skills you want:

```
/plugin install architectural-review@claude-skills
/plugin install prove-it@claude-skills
```

In the desktop app you can also browse and toggle the skills from **Settings → Plugins** after the marketplace has been added.

Restart your Claude Code session and the skills are available.

## Update

```
/plugin update architectural-review@claude-skills
/plugin update prove-it@claude-skills
```

Or update everything from this marketplace at once:

```
/plugin marketplace update claude-skills
```

## Uninstall

```
/plugin uninstall prove-it@claude-skills
/plugin marketplace remove claude-skills
```

## Available skills

### architectural-review

Evidence-grounded architectural review of a codebase. Produces a confidence-calibrated assessment of readability, maintainability, and quality, with each claim tied back to specific code that was read or traced. Triggers on requests like "review this codebase", "what should we refactor", "is this code aging well", or any broader-than-a-PR design review.

[→ plugins/architectural-review](plugins/architectural-review)

### prove-it

Proves an interactive UI works by driving it at a human pace through a real environment (real browser, real terminal, real launchable app) and producing a self-contained static evidence site (the **Prove It** viewer) the human reviewer can scrub through. Runs *after* tests pass — tests prove code correctness, this proves the human experience.

[→ plugins/prove-it](plugins/prove-it)

## Repo layout

```
claude-skills/
├── .claude-plugin/marketplace.json     # the marketplace manifest
└── plugins/
    ├── architectural-review/
    │   ├── .claude-plugin/plugin.json
    │   └── skills/architectural-review/
    │       ├── SKILL.md
    │       └── references/
    └── prove-it/
        ├── .claude-plugin/plugin.json
        └── skills/prove-it/
            ├── SKILL.md
            ├── README.md
            ├── scripts/
            ├── templates/
            └── docs/
```

## Adding a new skill

1. Create `plugins/<skill-name>/.claude-plugin/plugin.json`.
2. Put the skill at `plugins/<skill-name>/skills/<skill-name>/SKILL.md` (plus any supporting files alongside it).
3. Add an entry for the new plugin in `.claude-plugin/marketplace.json`.
4. Commit and push. Anyone subscribed to this marketplace can then run `/plugin install <skill-name>@claude-skills`.

## License

MIT — see [LICENSE](LICENSE).
