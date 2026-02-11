module
import Std.Time
import Std.Time.DateTime
public import Std

/-- A lightweight stopwatch to count the time -/
public structure Stopwatch where
  private mk::
  startTime : Std.Time.Timestamp
  stopTime : Option Std.Time.Timestamp
  private startTimeMonoNanos : Nat
  private stopTimeMonoNanos : Option Nat

/-- Create a new stopwatch starting at the current time. -/
public def Stopwatch.startNew : IO Stopwatch := return ⟨← Std.Time.Timestamp.now, none, ← IO.monoNanosNow, none⟩

/-- Is this stopwatch still active and measuring time -/
public def Stopwatch.isRunning (sw: Stopwatch) : Bool := sw.stopTime.isNone

/-- Return the elapsed time for this stopwatch -/
public def Stopwatch.elapsed (sw : Stopwatch) : IO Std.Time.Duration := do
  let lastRunningMoment := sw.stopTimeMonoNanos.getD (← IO.monoNanosNow)
  return Std.Time.Duration.ofNanoseconds (Std.Time.Nanosecond.Offset.ofNat (lastRunningMoment - sw.startTimeMonoNanos))

/-- Stop the stopwatch and record the stop time. No-op if the stopwatch is already stopped -/
public def Stopwatch.stop (sw : Stopwatch) : IO Stopwatch :=
  if !sw.isRunning then
    return sw
  else
    return ⟨sw.startTime, some (← Std.Time.Timestamp.now), sw.startTimeMonoNanos, ← IO.monoNanosNow⟩

instance : ToString Stopwatch where
  toString s := s!"Stopwatch started: {s.startTime}. (Active: {s.isRunning})"
