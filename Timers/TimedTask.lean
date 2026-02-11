module
public import Std.Time
import Timers.Stopwatch

namespace TimedTask

/-- A task paired with timing metadata for measuring its duration. -/
public structure TimedTask (α : Type) where
    private mk::
    completion : Task Unit
    private underlyingTask : Task α
    private stopwatchTask : Task (Except IO.Error Std.Time.Duration)
    private sw : Stopwatch

/-- Start measuring a task-producing IO action. -/
def startMeasuring (t : IO (Task α)) : IO (TimedTask α) := do
    let sw ← Stopwatch.startNew
    let task ← t
    let swt ← IO.mapTask (fun _ => do sw.elapsed) task
    let completion := swt.bind (fun _ => Task.pure ())
    return ⟨completion, task, swt, sw⟩

/-- Measure a pure task. The timer starts running as of the invocation. Useful when combined with long-running Task.spawn -/
public def startNewPure (t : (Task α)) : IO (TimedTask α) := startMeasuring (pure t)

/-- Measure an IO action, which is started immediately, preserving `IO.Error` in the task result. -/
public def startNew (act: IO α) : IO (TimedTask (Except IO.Error α)) := startMeasuring (do return ← IO.asTask act)

/-- Measure an IO action, which is started immediately, passing errors to the provided handler. -/
public def startNewIO (act : IO α) (onErr : IO.Error → α) : IO (TimedTask α) :=
  startMeasuring (do
    let t : Task α ← (act.catchExceptions (pure ∘ onErr)).asTask
    pure t)

/-- Measure an IO action, which is started immediately, panicking on `IO.Error`. -/
public def startNewIO! [Inhabited α] (act: IO α) : IO (TimedTask α) := startNewIO act (fun e => panic! s!"IO error: {e}")

/-! Accessors -/
/--  Blocks waiting for the task to complete, and return its result and measured duration. -/
public def TimedTask.get (mt : TimedTask α) : α := mt.underlyingTask.get

/--  Blocks waiting for the task to complete, and return its result and measured duration. -/
public def TimedTask.startTime (tt : TimedTask α) : Std.Time.Timestamp := tt.sw.startTime

public def TimedTask.getMeasured (mt : TimedTask α) : Except IO.Error (α × Std.Time.Duration) := do
    let d? := mt.stopwatchTask.get
    -- Should be finished by now
    let ret := mt.underlyingTask.get
    d?.bind (Except.ok ⟨ret, ·⟩)

/--  Blocks waiting for the task to complete, and return its result and measured duration. Panics on IO failures of the measurement task -/
public def TimedTask.getMeasured! [Inhabited α] (mt : TimedTask α) : (α × Std.Time.Duration) :=
    match mt.getMeasured with
    | Except.ok r => r
    | Except.error e => panic! s!"IO error: {e}"

/-- Access the underlying task -/
public def TimedTask.resultTask (mt : TimedTask α) : Task α :=
    mt.underlyingTask

/-- Access the task that computes the timing duration. -/
public def TimedTask.timingTask (mt : TimedTask α) : Task (Except IO.Error Std.Time.Duration) :=
    mt.stopwatchTask

public def TimedTask.bind (t : TimedTask α) (f : α → Task β) : IO (TimedTask β) := do
    let bound := t.underlyingTask.bind f
    let swt ← IO.mapTask (fun _ => do t.sw.elapsed) bound
    let completion := swt.bind (fun _ => Task.pure ())
    return ⟨completion, bound, swt, t.sw⟩
