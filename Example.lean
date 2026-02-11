module
import Timers

open Stopwatch
open TimedTask

def printMeasured {α} [ToString α] (label : String) (mt : TimedTask α) : IO Unit := do
  match mt.getMeasured with
    | Except.error e => IO.println s!"{label} error: {e}"
    | Except.ok r => IO.println s!"{label} result  {r.1} | duration: {r.2}"

public def main : IO Unit := do
  let sw ← Stopwatch.startNew
  IO.println s!"Elapsed: {(← sw.elapsed)}"
  IO.println "Example 1: IO action (sleep)"

  -- startNew spawns via IO.asTask so the TimedTask returns an Except
  let t1 : TimedTask (Except IO.Error String) ← startNew (do
    IO.println "Starting task"
    IO.sleep 3000
    return "done")

  -- startNewIO! panics on error
  let t1' : TimedTask String ← startNewIO! (do IO.sleep 3000; return "done")

  IO.println "Example 2: Task.pure"
  let t2 : TimedTask Nat ← startNewPure (Task.pure 42)

  IO.println "Example 3: Task.spawn pure computation"
  let t3 : TimedTask Nat ← startNewPure (Task.spawn (fun _ =>
    (List.range 1000000).foldl (fun acc n => acc + n) 0))

  -- Wait + print
  IO.sleep 4000 -- Note this won't affect measurements of the other tasks
  printMeasured "sleep" t1
  printMeasured "sleep_panic" t1'
  printMeasured "pure" t2
  printMeasured "spawn" t3

  -- Elapsed should be ~4s because the other tasks ran concurrently with the sleep
  IO.println s!"Elapsed: {(← sw.elapsed)}"
