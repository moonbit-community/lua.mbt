// Lua Parser Specification
// Based on Lua 5.4's lparser.h
// Parses Lua source code into an AST

///|
/// Parse errors
#derive(Eq, Debug, ToJson)
pub(all) suberror ParseError {
  UnexpectedToken(expected~ : String, actual~ : String, line~ : Int32)
  UnexpectedEof(line~ : Int32)
  InvalidSyntax(message~ : String, line~ : Int32)
}

///|
/// AST Expression nodes
#derive(Eq, Debug, ToJson)
pub(all) enum Expr {
  Nil
  Bool(Bool)
  Number(Double)
  String(String)
  Vararg // ...

  // Variables and fields
  Name(String)
  Index(Expr, Expr) // table[key]
  Field(Expr, String) // table.field

  // Binary operations
  Add(Expr, Expr)
  Sub(Expr, Expr)
  Mul(Expr, Expr)
  Div(Expr, Expr)
  Idiv(Expr, Expr)
  Mod(Expr, Expr)
  Pow(Expr, Expr)

  // Bitwise operations
  BAnd(Expr, Expr) // &
  BOr(Expr, Expr) // |
  BXor(Expr, Expr) // ~
  BNot(Expr) // ~expr (unary)
  Shl(Expr, Expr) // <<
  Shr(Expr, Expr) // >>

  // Comparison
  Eq(Expr, Expr)
  Ne(Expr, Expr)
  Lt(Expr, Expr)
  Le(Expr, Expr)
  Gt(Expr, Expr)
  Ge(Expr, Expr)

  // Logic
  And(Expr, Expr)
  Or(Expr, Expr)
  Not(Expr)

  // Unary arithmetic
  Neg(Expr) // -expr (unary minus)

  // Other
  Concat(Expr, Expr) // ..
  Len(Expr) // #expr
  Call(Expr, Array[Expr])
  MethodCall(Expr, String, Array[Expr]) // obj:method(args)
  TableConstructor(Array[(Expr?, Expr)]) // {[key]=value, value, ...}
  Function(Array[String], Bool, Stmt) // (params, is_vararg, body)
}

///|
/// AST Statement nodes
#derive(Eq, Debug, ToJson)
pub(all) enum Stmt {
  Block(Array[Stmt])
  Assign(Array[Expr], Array[Expr]) // lvalues = rvalues
  LocalDecl(Array[String], Array[Expr]) // local names = values
  FunctionCall(Expr, Array[Expr])
  MethodCall(Expr, String, Array[Expr]) // obj, method, args
  Return(Array[Expr])
  Break
  If(Expr, Stmt, Stmt?) // condition, then_block, else_block
  While(Expr, Stmt)
  Repeat(Stmt, Expr) // body, until_condition
  For(String, Expr, Expr, Expr?, Stmt) // name, start, end, step, body
  ForIn(Array[String], Array[Expr], Stmt) // names, iterators, body
  FunctionDef(String, Array[String], Bool, Stmt) // name, params, is_vararg, body
  LocalFunctionDef(String, Array[String], Bool, Stmt)
  Goto(String) // goto label_name
  Label(String) // ::label_name::
}

///|
/// Parser state
#declaration_only
pub type Parser

///|
/// Create a new parser from lexer
#declaration_only
pub fn Parser::new(lexer : @lex.Lexer) -> Parser {
  ...
}

///|
/// Parse a complete Lua chunk (top-level block)
#declaration_only
pub fn Parser::parse_chunk(self : Parser) -> Stmt raise ParseError {
  ...
}

///|
/// Parse a single statement
#declaration_only
pub fn Parser::parse_stmt(self : Parser) -> Stmt raise ParseError {
  ...
}

///|
/// Parse an expression
#declaration_only
pub fn Parser::parse_expr(self : Parser) -> Expr raise ParseError {
  ...
}
