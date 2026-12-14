// Lua VM Opcodes Implementation
// Based on Lua 5.4's lopcodes.h
// Implements 32-bit instruction encoding and decoding

// Bit field positions and sizes (from Lua 5.4 lopcodes.h)

///|
let size_op : Int32 = 7

///|
let size_a : Int32 = 8

///|
let size_b : Int32 = 8

///|
let size_c : Int32 = 8

///|
let size_bx : Int32 = 17 // SIZE_C + SIZE_B + 1

///|
let size_ax : Int32 = 25 // SIZE_Bx + SIZE_A

///|
let size_sj : Int32 = 25 // SIZE_Bx + SIZE_A

///|
let pos_op : Int32 = 0

///|
let pos_a : Int32 = 7 // POS_OP + SIZE_OP

///|
let pos_k : Int32 = 15 // POS_A + SIZE_A

///|
let pos_b : Int32 = 16 // POS_k + 1

///|
let pos_c : Int32 = 24 // POS_B + SIZE_B

///|
let pos_bx : Int32 = 15 // POS_k

///|
let pos_ax : Int32 = 7 // POS_A

///|
let pos_sj : Int32 = 7 // POS_A

// Offsets for signed arguments (excess K encoding)

///|
let offset_sbx : Int32 = 65535 // ((1 << 17) - 1) >> 1

///|
let offset_sj : Int32 = 16777215 // ((1 << 25) - 1) >> 1

///|
/// 32-bit instruction representation
#derive(Eq, Debug)
pub struct Instruction {
  bits : UInt32
}

///|
/// Helper: Create a bitmask with n 1-bits starting at position p
fn mask(n : Int32, p : Int32) -> UInt32 {
  let one = (1).reinterpret_as_uint()
  ((one << n) - one) << p
}

///|
/// Helper: Set a field in the instruction
fn set_field(bits : UInt32, value : Int32, pos : Int32, size : Int32) -> UInt32 {
  let m = mask(size, pos)
  (bits & m.lnot()) | ((value.reinterpret_as_uint() << pos) & m)
}

///|
/// Helper: Get a field from the instruction
fn get_field(bits : UInt32, pos : Int32, size : Int32) -> Int32 {
  ((bits >> pos) & mask(size, 0)).reinterpret_as_int()
}

///|
/// Helper: Map OpCode to integer
pub fn opcode_to_int(op : OpCode) -> Int32 {
  match op {
    Move => 0
    LoadK => 1
    LoadKX => 2
    LoadFalse => 3
    LoadTrue => 4
    LoadNil => 5
    Add => 6
    Sub => 7
    Mul => 8
    Div => 9
    Idiv => 10
    Mod => 11
    Pow => 12
    Unm => 13
    Concat => 14
    Len => 15
    BNot => 16
    BAnd => 17
    BOr => 18
    BXor => 19
    Shl => 20
    Shr => 21
    Eq => 22
    Lt => 23
    Le => 24
    Not => 25
    Test => 26
    Jmp => 27
    Return => 28
    Call => 29
    NewTable => 30
    GetTable => 31
    SetTable => 32
    SetList => 33
    Closure => 34
    GetUpval => 35
    SetUpval => 36
    GetGlobal => 37
    SetGlobal => 38
    Vararg => 39
  }
}

///|
/// Helper: Map integer to OpCode
fn int_to_opcode(i : Int32) -> OpCode {
  match i {
    0 => OpCode::Move
    1 => OpCode::LoadK
    2 => OpCode::LoadKX
    3 => OpCode::LoadFalse
    4 => OpCode::LoadTrue
    5 => OpCode::LoadNil
    6 => OpCode::Add
    7 => OpCode::Sub
    8 => OpCode::Mul
    9 => OpCode::Div
    10 => OpCode::Idiv
    11 => OpCode::Mod
    12 => OpCode::Pow
    13 => OpCode::Unm
    14 => OpCode::Concat
    15 => OpCode::Len
    16 => OpCode::BNot
    17 => OpCode::BAnd
    18 => OpCode::BOr
    19 => OpCode::BXor
    20 => OpCode::Shl
    21 => OpCode::Shr
    22 => OpCode::Eq
    23 => OpCode::Lt
    24 => OpCode::Le
    25 => OpCode::Not
    26 => OpCode::Test
    27 => OpCode::Jmp
    28 => OpCode::Return
    29 => OpCode::Call
    30 => OpCode::NewTable
    31 => OpCode::GetTable
    32 => OpCode::SetTable
    33 => OpCode::SetList
    34 => OpCode::Closure
    35 => OpCode::GetUpval
    36 => OpCode::SetUpval
    37 => OpCode::GetGlobal
    38 => OpCode::SetGlobal
    39 => OpCode::Vararg
    _ => OpCode::Move // Default fallback
  }
}

///|
/// Create an ABC format instruction
pub fn Instruction::abc(
  op : OpCode,
  a : Int32,
  b : Int32,
  c : Int32,
  k : Bool,
) -> Instruction {
  let zero = (0).reinterpret_as_uint()
  let mut bits = zero
  bits = set_field(bits, opcode_to_int(op), pos_op, size_op)
  bits = set_field(bits, a, pos_a, size_a)
  bits = set_field(bits, if k { 1 } else { 0 }, pos_k, 1)
  bits = set_field(bits, b, pos_b, size_b)
  bits = set_field(bits, c, pos_c, size_c)
  Instruction::{ bits, }
}

///|
/// Create an ABx format instruction
pub fn Instruction::abx(op : OpCode, a : Int32, bx : Int32) -> Instruction {
  let zero = (0).reinterpret_as_uint()
  let mut bits = zero
  bits = set_field(bits, opcode_to_int(op), pos_op, size_op)
  bits = set_field(bits, a, pos_a, size_a)
  bits = set_field(bits, bx, pos_bx, size_bx)
  Instruction::{ bits, }
}

///|
/// Create an AsBx format instruction
pub fn Instruction::asbx(op : OpCode, a : Int32, sbx : Int32) -> Instruction {
  let zero = (0).reinterpret_as_uint()
  let mut bits = zero
  bits = set_field(bits, opcode_to_int(op), pos_op, size_op)
  bits = set_field(bits, a, pos_a, size_a)
  bits = set_field(bits, sbx + offset_sbx, pos_bx, size_bx)
  Instruction::{ bits, }
}

///|
/// Create an Ax format instruction
pub fn Instruction::ax(op : OpCode, ax : Int32) -> Instruction {
  let zero = (0).reinterpret_as_uint()
  let mut bits = zero
  bits = set_field(bits, opcode_to_int(op), pos_op, size_op)
  bits = set_field(bits, ax, pos_ax, size_ax)
  Instruction::{ bits, }
}

///|
/// Create an sJ format instruction
pub fn Instruction::sj(op : OpCode, sj : Int32) -> Instruction {
  let zero = (0).reinterpret_as_uint()
  let mut bits = zero
  bits = set_field(bits, opcode_to_int(op), pos_op, size_op)
  bits = set_field(bits, sj + offset_sj, pos_sj, size_sj)
  Instruction::{ bits, }
}

///|
/// Extract opcode from instruction
pub fn Instruction::get_opcode(self : Instruction) -> OpCode {
  let op = get_field(self.bits, pos_op, size_op)
  int_to_opcode(op)
}

///|
/// Extract A field from instruction
pub fn Instruction::get_a(self : Instruction) -> Int32 {
  get_field(self.bits, pos_a, size_a)
}

///|
/// Extract B field from ABC instruction
pub fn Instruction::get_b(self : Instruction) -> Int32 {
  get_field(self.bits, pos_b, size_b)
}

///|
/// Extract C field from ABC instruction
pub fn Instruction::get_c(self : Instruction) -> Int32 {
  get_field(self.bits, pos_c, size_c)
}

///|
/// Extract k (constant) flag from instruction
pub fn Instruction::get_k(self : Instruction) -> Bool {
  get_field(self.bits, pos_k, 1) != 0
}

///|
/// Extract Bx field from ABx instruction
pub fn Instruction::get_bx(self : Instruction) -> Int32 {
  get_field(self.bits, pos_bx, size_bx)
}

///|
/// Extract sBx field from AsBx instruction
pub fn Instruction::get_sbx(self : Instruction) -> Int32 {
  get_field(self.bits, pos_bx, size_bx) - offset_sbx
}

///|
/// Extract Ax field from Ax instruction
pub fn Instruction::get_ax(self : Instruction) -> Int32 {
  get_field(self.bits, pos_ax, size_ax)
}

///|
/// Extract sJ field from sJ instruction
pub fn Instruction::get_sj(self : Instruction) -> Int32 {
  get_field(self.bits, pos_sj, size_sj) - offset_sj
}

///|
/// Get the encoding format of an opcode
pub fn op_mode(op : OpCode) -> OpMode {
  match op {
    // ABC format
    Move
    | Add
    | Sub
    | Mul
    | Div
    | Idiv
    | Mod
    | Pow
    | Unm
    | Concat
    | BNot
    | BAnd
    | BOr
    | BXor
    | Shl
    | Shr
    | Eq
    | Lt
    | Le
    | Not
    | Call
    | GetTable
    | SetTable
    | SetList
    | GetUpval
    | SetUpval => OpMode::ABC
    // ABx format
    LoadK | Closure => OpMode::ABx
    // AsBx format (currently using ABx for LoadK, but could have AsBx ops)
    _ if op == OpCode::LoadKX ||
      op == OpCode::LoadFalse ||
      op == OpCode::LoadTrue ||
      op == OpCode::LoadNil ||
      op == OpCode::NewTable => OpMode::ABC
    // sJ format
    Jmp | Return => OpMode::SJ
    // Default to ABC
    _ => OpMode::ABC
  }
}
