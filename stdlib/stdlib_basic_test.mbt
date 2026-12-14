// Basic tests for Lua standard library

///|
test "type function" {
  inspect(@stdlib.type_(@value.TValue::nil()), content="nil")
  inspect(@stdlib.type_(@value.TValue::boolean(true)), content="boolean")
  inspect(@stdlib.type_(@value.TValue::integer(42L)), content="number")
}

///|
test "tostring function" {
  inspect(@stdlib.tostring(@value.TValue::integer(42L)), content="42")
  inspect(@stdlib.tostring(@value.TValue::boolean(true)), content="true")
  inspect(@stdlib.tostring(@value.TValue::nil()), content="nil")
}

///|
test "tonumber function" {
  let val = try! @stdlib.tonumber(@value.TValue::integer(42L))
  assert_true(val.is_number())
  let result = Ok(@stdlib.tonumber(@value.TValue::boolean(true))) catch {
    e => Err(e)
  }
  guard result is Err(@stdlib.StdlibError::TypeMismatch(_)) else {
    fail("Expected TypeMismatch error")
  }
}

///|
test "assert function" {
  let val = try! @stdlib.assert_(@value.TValue::boolean(true))
  assert_true(val.to_boolean())
  let result = Ok(
    @stdlib.assert_(@value.TValue::boolean(false), message="Test assertion"),
  ) catch {
    e => Err(e)
  }
  guard result is Err(@stdlib.StdlibError::InvalidArgument(_)) else {
    fail("Expected InvalidArgument error for false assertion")
  }
}

///|
test "math.abs function" {
  let val = try! @stdlib.math_abs(@value.TValue::integer(-42L))
  debug_inspect(val.to_integer(), content="42")
  let val2 = try! @stdlib.math_abs(@value.TValue::number(-3.14))
  debug_inspect(val2.to_number(), content="3.14")
}

///|
test "math.floor and ceil functions" {
  let floor_val = try! @stdlib.math_floor(@value.TValue::number(3.7))
  debug_inspect(floor_val.to_number(), content="3")
  let ceil_val = try! @stdlib.math_ceil(@value.TValue::number(3.2))
  debug_inspect(ceil_val.to_number(), content="4")
}

///|
test "math.sqrt function" {
  let val = try! @stdlib.math_sqrt(@value.TValue::integer(16L))
  debug_inspect(val.to_number(), content="4")
}

///|
test "register stdlib in state" {
  let state = @state.LuaState::new()
  @stdlib.register_stdlib(state)

  // Check that basic functions are registered
  assert_true(state.has_global("print"))
  assert_true(state.has_global("type"))
  assert_true(state.has_global("tonumber"))
}
