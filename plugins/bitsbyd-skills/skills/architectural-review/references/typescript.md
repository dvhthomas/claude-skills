# TypeScript / Node.js notes

Apply these alongside the four review dimensions in `SKILL.md`.

- `any` and unchecked `as` casts erode the type system's value. Treat as state-management findings.
- Discriminated unions over flag fields. `{kind: 'paid', paidAt: Date} | {kind: 'pending'}` beats `{status: string, paidAt?: Date}`.
- `readonly` on fields and `ReadonlyArray` on parameters are cheap and document intent.
- Async functions that don't await internal calls are a common source of unhandled rejections.
