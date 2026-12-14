// Basic tests for Lua state management

///|
test "create new state" {
  let state = @state.LuaState::new()
  inspect(state.stack_size(), content="0")
}

///|
test "push and pop values" {
  let state = @state.LuaState::new()
  state.push(@value.TValue::integer(42L))
  inspect(state.stack_size(), content="1")
  let val = try! state.pop()
  assert_true(val.is_integer())
  inspect(state.stack_size(), content="0")
}

///|
test "stack indexing" {
  let state = @state.LuaState::new()
  state.push(@value.TValue::integer(1L))
  state.push(@value.TValue::integer(2L))
  state.push(@value.TValue::integer(3L))

  // Positive indices (1-based from bottom)
  let val1 = try! state.get(1)
  debug_inspect(val1.to_integer(), content="1")

  // Negative indices (from top)
  let val_top = try! state.get(-1)
  debug_inspect(val_top.to_integer(), content="3")
}

///|
test "global variables" {
  let state = @state.LuaState::new()
  state.set_global("x", @value.TValue::integer(100L))
  assert_true(state.has_global("x"))
  let val = state.get_global("x")
  debug_inspect(val.to_integer(), content="100")
}

///|
test "stack overflow error" {
  let state = @state.LuaState::new()
  let result = Ok(state.get(100)) catch { e => Err(e) }
  guard result is Err(@state.StateError::InvalidStackIndex(_)) else {
    fail("Expected InvalidStackIndex error")
  }
}
