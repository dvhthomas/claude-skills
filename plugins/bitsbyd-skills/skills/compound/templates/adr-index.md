# Decision records

An ADR records **a choice between viable options that is now binding**. It is
dated, immutable, and cited by its slug. Reversing one means writing a new record
that says so — never editing the old one.

Filenames are `YYYY-MM-DD-kebab-slug.md`, dated and never numbered: a sequence
number needs a central allocator, and two branches writing on the same day both
take the next free one with no merge conflict, producing two records that share an
id. The slug is the identity; the date only sorts the directory.

Shape and required front matter: see the `compound` skill's ADR template.

## Index

| Date | Decision | Status | Tags |
|---|---|---|---|
| YYYY-MM-DD | [Imperative title](YYYY-MM-DD-slug.md) | accepted | tag |
