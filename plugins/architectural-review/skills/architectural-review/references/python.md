# Python notes

Apply these alongside the four review dimensions in `SKILL.md`.

- Mutable default arguments (`def f(x=[])`) are almost always a bug. Search for them.
- Frozen dataclasses for value objects; regular dataclasses for entities; handwritten `__init__` only when there's real behavior.
- Type hints that lie (`Optional` everywhere, `Any` as escape hatch) are worse than no hints.
