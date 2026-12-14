// Lua Lexer Specification
// Based on Lua 5.4's llex.h
// Tokenizes Lua source code

///|
/// Lua token types
#derive(Eq, Debug, ToJson)
pub(all) enum TokenType {
  // Literals
  TkNumber
  TkString
  TkName // identifiers

  // Keywords
  TkAnd
  TkBreak
  TkDo
  TkElse
  TkElseif
  TkEnd
  TkFalse
  TkFor
  TkFunction
  TkGoto
  TkIf
  TkIn
  TkLocal
  TkNil
  TkNot
  TkOr
  TkRepeat
  TkReturn
  TkThen
  TkTrue
  TkUntil
  TkWhile

  // Operators
  TkPlus // +
  TkMinus // -
  TkMul // *
  TkDiv // /
  TkFloorDiv // //
  TkMod // %
  TkPow // ^
  TkLen // #
  TkBitAnd // &
  TkBitOr // |
  TkBitXor // ~
  TkShl // <<
  TkShr // >>
  TkConcat // ..
  TkDots // ...
  TkEq // ==
  TkNe // ~=
  TkLe // <=
  TkGe // >=
  TkLt // <
  TkGt // >
  TkAssign // =

  // Delimiters
  TkLparen // (
  TkRparen // )
  TkLbrace // {
  TkRbrace // }
  TkLbracket // [
  TkRbracket // ]
  TkSemicolon // ;
  TkColon // :
  TkDoubleColon // ::
  TkComma // ,
  TkDot // .
  TkEof
}

///|
/// Lexer errors
#derive(Eq, Debug, ToJson)
pub(all) suberror LexError {
  UnexpectedChar(pos~ : Int32, char~ : Char)
  UnterminatedString(pos~ : Int32)
  InvalidNumber(pos~ : Int32, text~ : String)
  InvalidEscape(pos~ : Int32, char~ : Char)
  InvalidLongString(pos~ : Int32)
  UnterminatedLongString(pos~ : Int32)
}

///|
/// Token with position information
#derive(Eq, Debug, ToJson)
pub(all) struct Token {
  type_ : TokenType
  lexeme : String
  line : Int32
  column : Int32
}

///|
/// Lexer state
#declaration_only
pub type Lexer

///|
/// Create a new lexer from source code
#declaration_only
pub fn Lexer::new(source : String) -> Lexer {
  ...
}

///|
/// Get the next token
#declaration_only
pub fn Lexer::next_token(self : Lexer) -> Token raise LexError {
  ...
}

///|
/// Peek at the next token without consuming it
#declaration_only
pub fn Lexer::peek_token(self : Lexer) -> Token raise LexError {
  ...
}

///|
/// Check if we've reached end of input
#declaration_only
pub fn Lexer::is_eof(self : Lexer) -> Bool {
  ...
}

///|
/// Get current line number
#declaration_only
pub fn Lexer::current_line(self : Lexer) -> Int32 {
  ...
}

///|
/// Get current column number
#declaration_only
pub fn Lexer::current_column(self : Lexer) -> Int32 {
  ...
}
