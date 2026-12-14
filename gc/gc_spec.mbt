// Lua Garbage Collector Specification
// Based on Lua 5.4's lgc.h
// Manages memory and garbage collection for Lua values

///|
/// GC errors
#derive(Eq, Debug, ToJson)
pub(all) suberror GCError {
  OutOfMemory
  InvalidObject
}

///|
/// GC object colors (tri-color marking)
#derive(Eq, Debug, ToJson)
pub(all) enum GCColor {
  White
  Gray
  Black
}

///|
/// GC statistics
#derive(Eq, Debug, ToJson)
pub(all) struct GCStats {
  total_bytes : Int32
  gc_threshold : Int32
  num_objects : Int32
  num_collections : Int32
}

///|
/// Garbage collector state
#declaration_only
pub type GC

///|
/// Create a new GC
#declaration_only
pub fn GC::new() -> GC {
  ...
}

///|
/// Allocate a new GC object (for strings, tables, etc.)
#declaration_only
pub fn GC::allocate(self : GC, size : Int32) -> Int32 raise GCError {
  ...
}

///|
/// Mark an object as reachable
#declaration_only
pub fn GC::mark(self : GC, object_id : Int32) -> Unit {
  ...
}

///|
/// Run a garbage collection cycle
#declaration_only
pub fn GC::collect(self : GC) -> Int32 {
  ...
}

///|
/// Get GC statistics
#declaration_only
pub fn GC::stats(self : GC) -> GCStats {
  ...
}

///|
/// Set GC pause (how long GC waits before collecting)
#declaration_only
pub fn GC::set_pause(self : GC, pause : Int32) -> Unit {
  ...
}

///|
/// Set GC step multiplier (how much work GC does per step)
#declaration_only
pub fn GC::set_step_mul(self : GC, mul : Int32) -> Unit {
  ...
}

///|
/// Force a full garbage collection
#declaration_only
pub fn GC::full_collect(self : GC) -> Int32 {
  ...
}
