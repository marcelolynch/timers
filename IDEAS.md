# Ideas 
1. Add a non-blocking measured result: `TimedTask.measuredTask : Task (Except IO.Error (α × Duration))`.
1. Expand the interface for parity with `Task`  (`TimedTask.map` / `TimedTask.mapM` / `TimedTask.bindIO` / `TimedTask.cancel`
1. Add `TimedTask.elapsed : IO Duration` to poll progress while the task runs.
1. Add a single-shot helper: `measure (act : IO α) : IO (Except IO.Error (α × Duration))`.
1. Add `onComplete` or a timed wrapper that records/logs duration on completion.
1. Introduce a `Clock`/`TimeSource` abstraction (monotonic vs wall) for deterministic tests and alternate time bases.
1. Clarify semantics for `startNewPure` (measures from now to completion, not total runtime).
1. Allow passing a known start time to measure total runtime of already-running tasks.
1. Cancellation and timeouts: `TimedTask.cancel`, `TimedTask.withTimeout` ()
1. Add `TimedTask.wait : IO Unit` (or expose `completionTask`) to await completion without retrieving a result.
1. Add multi-segment timing to stopwatch?
1. Generalize error handling to support a custom error type (e.g. `Except ε α`).
