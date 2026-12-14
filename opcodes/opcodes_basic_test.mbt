// Basic tests for Lua opcodes and instruction encoding

///|
test "create ABC instruction" {
  let instr = @opcodes.Instruction::abc(@opcodes.OpCode::Add, 1, 2, 3, false)
  json_inspect(instr.get_opcode(), content="Add")
  inspect(instr.get_a(), content="1")
  inspect(instr.get_b(), content="2")
  inspect(instr.get_c(), content="3")
  assert_false(instr.get_k())
}

///|
test "create ABx instruction" {
  let instr = @opcodes.Instruction::abx(@opcodes.OpCode::LoadK, 0, 100)
  json_inspect(instr.get_opcode(), content="LoadK")
  inspect(instr.get_a(), content="0")
  inspect(instr.get_bx(), content="100")
}

///|
test "create AsBx instruction" {
  let instr = @opcodes.Instruction::asbx(@opcodes.OpCode::LoadK, 1, -50)
  json_inspect(instr.get_opcode(), content="LoadK")
  inspect(instr.get_a(), content="1")
  inspect(instr.get_sbx(), content="-50")
}

///|
test "create sJ instruction for jumps" {
  let instr = @opcodes.Instruction::sj(@opcodes.OpCode::Jmp, 100)
  json_inspect(instr.get_opcode(), content="Jmp")
  inspect(instr.get_sj(), content="100")
}

///|
test "opcode modes" {
  json_inspect(@opcodes.op_mode(@opcodes.OpCode::Add), content="ABC")
  json_inspect(@opcodes.op_mode(@opcodes.OpCode::LoadK), content="ABx")
  json_inspect(@opcodes.op_mode(@opcodes.OpCode::Jmp), content="SJ")
}
