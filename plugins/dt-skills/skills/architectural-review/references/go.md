# Go notes

Apply these alongside the four review dimensions in `SKILL.md`.

- Define interfaces at the consumer, not alongside the type that implements them. An interface in the same package as its only implementation usually means the abstraction was invented, not discovered.
- Accept interfaces, return concrete types.
- Goroutine ownership: every `go f()` in a long-lived service should have a clear stop signal. Without one it's a leak waiting to happen.
- Wrap errors with `fmt.Errorf("doing X: %w", err)`. `if err != nil { return err }` strips the trail.
- `interface{}` / `any` belongs at boundaries (decoding, generic containers); spreading inward is a state-management smell.
- Receiver consistency: pick value or pointer per type and stick with it.
- Channel direction in signatures (`<-chan`, `chan<-`) documents intent that bidirectional channels don't.
