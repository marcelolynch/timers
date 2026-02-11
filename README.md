# TimedTasks

Small Lean utilities for timing `Task` and `IO` actions.

1. `Stopwatch`: lightweight timer counting elapsed duration using the monotonic clock.
2. `TimedTask`: run a task while measuring its duration.

### Examples

See [Example.lean](Example.lean) (run with `lake exe examples`)

```lean
import Timers

open Stopwatch
open TimedTask

def demo : IO Unit := do
  let sw ← Stopwatch.startNew
  IO.println s!"Elapsed: {(← sw.elapsed)}"

  let t1 : TimedTask (Except IO.Error String) ← startNew (do
    IO.sleep 3000
    return "done")

  match t1.getMeasured with
  | Except.ok r => IO.println s!"result: {r.1}, duration: {r.2}"
  | Except.error e => IO.println s!"error: {e}"
```