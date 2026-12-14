// Lua Bytecode Compiler Specification
// Based on Lua 5.4's lcode.h
// Compiles AST to bytecode

///|
/// Compilation errors
#derive(Eq, Debug, ToJson)
pub(all) suberror CompileError {
  TooManyLocals(line~ : Int32)
  TooManyConstants(line~ : Int32)
  InvalidJumpTarget(line~ : Int32)
  UndefinedVariable(name~ : String, line~ : Int32)
  BreakOutsideLoop(line~ : Int32)
  InvalidSyntax(message~ : String, line~ : Int32)
}

///|
/// Compiler state
#declaration_only
pub type Compiler

///|
/// Create a new compiler
#declaration_only
pub fn Compiler::new() -> Compiler {
  ...
}

///|
/// Compile a statement into bytecode
#declaration_only
pub fn Compiler::compile_stmt(
  self : Compiler,
  stmt : @parse.Stmt,
) -> Unit raise CompileError {
  ...
}

///|
/// Compile an expression into bytecode and return the register containing the result
#declaration_only
pub fn Compiler::compile_expr(
  self : Compiler,
  expr : @parse.Expr,
) -> Int32 raise CompileError {
  ...
}

///|
/// Finalize and get the compiled prototype
#declaration_only
pub fn Compiler::finish(
  self : Compiler,
  param_count : Int32,
  is_vararg : Bool,
) -> @proto.Proto[@value.TValue] {
  ...
}

///|
/// Compile a complete Lua chunk to bytecode
#declaration_only
pub fn compile(
  stmt : @parse.Stmt,
) -> @proto.Proto[@value.TValue] raise CompileError {
  ...
}
