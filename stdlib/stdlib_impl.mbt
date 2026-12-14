// Lua Standard Library Implementation
// Based on Lua 5.4's standard library modules
// Provides core Lua functions like print, type, tonumber, etc.

///|
/// print(...) - Print values to stdout
pub fn print(values : Array[@value.TValue]) -> Unit {
  let parts : Array[String] = []
  for value in values {
    parts.push(tostring(value))
  }
  println(parts.join("\t"))
}

///|
/// type(value) - Get the type name of a value
pub fn type_(value : @value.TValue) -> String {
  match value {
    @value.TValue::Nil => "nil"
    @value.TValue::Boolean(_) => "boolean"
    @value.TValue::Integer(_) | @value.TValue::Number(_) => "number"
    @value.TValue::String(_) => "string"
    @value.TValue::Function(_) | @value.TValue::NativeFunction(_) => "function"
    @value.TValue::Table(_) => "table"
  }
}

///|
/// tonumber(value) - Convert value to number
pub fn tonumber(value : @value.TValue) -> @value.TValue raise StdlibError {
  match value {
    @value.TValue::Integer(_) | @value.TValue::Number(_) => value
    @value.TValue::String(s) => {
      // Try to parse as number (supports decimal and hex)
      let num = if s.has_prefix("0x") || s.has_prefix("0X") {
        // Parse hexadecimal
        let hex_str = s[2:].to_owned()
        match parse_hex_string(hex_str) {
          Some(n) => n.to_double()
          None =>
            raise StdlibError::InvalidArgument(
              func="tonumber",
              arg=1,
              message="invalid hex number",
            )
        }
      } else {
        // Parse decimal
        @string.parse_double(s) catch {
          _ =>
            raise StdlibError::InvalidArgument(
              func="tonumber",
              arg=1,
              message="invalid number",
            )
        }
      }
      @value.TValue::number(num)
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="tonumber",
        expected="number or string",
        actual=type_(value),
      )
  }
}

///|
/// Parse a hexadecimal string to an integer
fn parse_hex_string(hex_str : String) -> Int32? {
  let mut result = 0
  for i = 0; i < hex_str.length(); i = i + 1 {
    let c = hex_str[i]
    let digit = match c.to_int().unsafe_to_char() {
      '0' => 0
      '1' => 1
      '2' => 2
      '3' => 3
      '4' => 4
      '5' => 5
      '6' => 6
      '7' => 7
      '8' => 8
      '9' => 9
      'a' | 'A' => 10
      'b' | 'B' => 11
      'c' | 'C' => 12
      'd' | 'D' => 13
      'e' | 'E' => 14
      'f' | 'F' => 15
      _ => return None
    }
    result = result * 16 + digit
  }
  Some(result)
}

///|
/// tostring(value) - Convert value to string
pub fn tostring(value : @value.TValue) -> String {
  value.to_string()
}

///|
/// assert(condition, message) - Assert a condition is true
pub fn assert_(
  condition : @value.TValue,
  message? : String,
) -> @value.TValue raise StdlibError {
  if condition.to_boolean() {
    condition
  } else {
    let msg = match message {
      Some(m) => m
      None => "assertion failed!"
    }
    raise StdlibError::InvalidArgument(func="assert", arg=1, message=msg)
  }
}

///|
/// Math library functions

///|
/// math.abs(x) - Absolute value
pub fn math_abs(x : @value.TValue) -> @value.TValue raise StdlibError {
  match x {
    @value.TValue::Integer(i) =>
      if i < 0L {
        @value.TValue::integer(-i)
      } else {
        @value.TValue::integer(i)
      }
    @value.TValue::Number(n) => @value.TValue::number(n.abs())
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.abs",
        expected="number",
        actual=type_(x),
      )
  }
}

///|
/// math.floor(x) - Round down
pub fn math_floor(x : @value.TValue) -> @value.TValue raise StdlibError {
  match x {
    @value.TValue::Integer(i) => @value.TValue::integer(i)
    @value.TValue::Number(n) => @value.TValue::number(n.floor())
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.floor",
        expected="number",
        actual=type_(x),
      )
  }
}

///|
/// math.ceil(x) - Round up
pub fn math_ceil(x : @value.TValue) -> @value.TValue raise StdlibError {
  match x {
    @value.TValue::Integer(i) => @value.TValue::integer(i)
    @value.TValue::Number(n) => @value.TValue::number(n.ceil())
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.ceil",
        expected="number",
        actual=type_(x),
      )
  }
}

///|
/// math.sqrt(x) - Square root
pub fn math_sqrt(x : @value.TValue) -> @value.TValue raise StdlibError {
  let num = x.to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.sqrt",
        expected="number",
        actual=type_(x),
      )
  }
  if num < 0.0 {
    raise StdlibError::InvalidArgument(
      func="math.sqrt",
      arg=1,
      message="negative number",
    )
  }
  @value.TValue::number(num.sqrt())
}

///|
/// String library functions

///|
/// string.len(s) - String length
pub fn string_len(s : @value.TValue) -> Int32 raise StdlibError {
  match s {
    @value.TValue::String(str) => str.length()
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.len",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.sub(s, i, j) - Substring
/// Lua uses 1-based indexing and supports negative indices
pub fn string_sub(
  s : @value.TValue,
  i : Int32,
  j? : Int32,
) -> String raise StdlibError {
  match s {
    @value.TValue::String(str) => {
      let len = str.length()

      // Convert Lua 1-based index to 0-based, handle negative indices
      fn normalize_index(idx : Int32, len : Int32) -> Int32 {
        if idx < 0 {
          len + idx + 1 // Negative index counts from end
        } else if idx == 0 {
          1 // Lua treats 0 as 1
        } else {
          idx
        }
      }

      let start = normalize_index(i, len)
      let end = match j {
        Some(j_val) => normalize_index(j_val, len)
        None => len
      }

      // Clamp to valid range
      let start_idx = if start < 1 { 0 } else { start - 1 } // Convert to 0-based
      let end_idx = if end > len { len } else { end }

      if start_idx >= len || end_idx < start {
        "" // Empty string if invalid range
      } else {
        // MoonBit string slicing uses 0-based indexing
        let actual_end = end_idx
        if start_idx >= actual_end {
          ""
        } else {
          str[start_idx:actual_end].to_owned()
        }
      }
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.sub",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.upper(s) - Convert to uppercase
pub fn string_upper(s : @value.TValue) -> String raise StdlibError {
  match s {
    @value.TValue::String(str) => {
      // Build uppercase string character by character
      let mut result = ""
      let len = str.length()
      for i = 0; i < len; i = i + 1 {
        let code = str[i] // UInt16
        // Convert lowercase a-z (97-122) to uppercase A-Z (65-90)
        if code >= 97 && code <= 122 {
          let upper_code = code - 32
          result = result + upper_code.to_int().unsafe_to_char().to_string()
        } else {
          result = result + code.to_int().unsafe_to_char().to_string()
        }
      }
      result
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.upper",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.lower(s) - Convert to lowercase
pub fn string_lower(s : @value.TValue) -> String raise StdlibError {
  match s {
    @value.TValue::String(str) => {
      // Build lowercase string character by character
      let mut result = ""
      let len = str.length()
      for i = 0; i < len; i = i + 1 {
        let code = str[i] // UInt16
        // Convert uppercase A-Z (65-90) to lowercase a-z (97-122)
        if code >= 65 && code <= 90 {
          let lower_code = code + 32
          result = result + lower_code.to_int().unsafe_to_char().to_string()
        } else {
          result = result + code.to_int().unsafe_to_char().to_string()
        }
      }
      result
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.lower",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.rep(s, n) - Repeat a string n times
pub fn string_rep(s : @value.TValue, n : Int32) -> String raise StdlibError {
  match s {
    @value.TValue::String(str) => {
      if n < 0 {
        raise StdlibError::InvalidArgument(
          func="string.rep",
          arg=2,
          message="negative repetition count",
        )
      }
      if n == 0 {
        return ""
      }
      let mut result = ""
      for _i = 0; _i < n; _i = _i + 1 {
        result = result + str
      }
      result
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.rep",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.reverse(s) - Reverse a string
pub fn string_reverse(s : @value.TValue) -> String raise StdlibError {
  match s {
    @value.TValue::String(str) => {
      let len = str.length()
      let mut result = ""
      for i = len - 1; i >= 0; i = i - 1 {
        result = result + str[i].to_int().unsafe_to_char().to_string()
      }
      result
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.reverse",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// Helper: Check if character (UInt16 from string indexing) matches a character class
fn matches_class(ch : UInt16, class : UInt16) -> Bool {
  match class.to_int().unsafe_to_char() {
    'a' => {
      let c = ch.to_int().unsafe_to_char()
      (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') // letters
    }
    'c' => ch.to_int() < 32 || ch.to_int() == 127 // control chars
    'd' => {
      let c = ch.to_int().unsafe_to_char()
      c >= '0' && c <= '9' // digits
    }
    'l' => {
      let c = ch.to_int().unsafe_to_char()
      c >= 'a' && c <= 'z' // lowercase
    }
    'p' => {
      // punctuation
      let c = ch.to_int()
      (c >= 33 && c <= 47) ||
      (c >= 58 && c <= 64) ||
      (c >= 91 && c <= 96) ||
      (c >= 123 && c <= 126)
    }
    's' => {
      let c = ch.to_int().unsafe_to_char()
      c == ' ' ||
      c == '\t' ||
      c == '\n' ||
      c == '\r' ||
      c == '\u000b' ||
      c == '\u000c' // space
    }
    'u' => {
      let c = ch.to_int().unsafe_to_char()
      c >= 'A' && c <= 'Z' // uppercase
    }
    'w' => {
      let c = ch.to_int().unsafe_to_char()
      (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (c >= '0' && c <= '9') ||
      c == '_' // alphanumeric
    }
    'x' => {
      let c = ch.to_int().unsafe_to_char()
      (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') // hex
    }
    'z' => ch.to_int() == 0 // null
    _ => false
  }
}

///|
/// Helper: Match pattern against string starting at given positions
/// Returns (matched_length, end_pos) or (-1, -1) if no match
fn match_pattern(
  str : String,
  str_pos : Int32,
  pat : String,
  pat_pos : Int32,
) -> (Int32, Int32) {
  let str_len = str.length()
  let pat_len = pat.length()

  // End of pattern - success
  if pat_pos >= pat_len {
    return (0, str_pos)
  }

  // Check for quantifiers (* or +)
  let has_quantifier = pat_pos + 1 < pat_len &&
    (pat[pat_pos + 1] == '*' || pat[pat_pos + 1] == '+')

  if has_quantifier {
    let quantifier = pat[pat_pos + 1]
    let pat_char = pat[pat_pos]
    let is_class = pat_char == '%' && pat_pos + 2 <= pat_len

    if quantifier == '*' {
      // * means 0 or more - try matching rest of pattern first (greedy)
      let (_, end1) = match_pattern(str, str_pos, pat, pat_pos + 2)
      if end1 >= 0 {
        return (str_pos - str_pos, end1) // 0 matches
      }

      // Try matching 1 or more times
      let mut pos = str_pos
      while pos < str_len {
        let ch = str[pos]
        let matches = if is_class {
          matches_class(ch, pat[pat_pos + 1])
        } else if pat_char == '.' {
          true
        } else {
          ch == pat_char
        }

        if !matches {
          break
        }
        pos = pos + 1

        // Try matching rest of pattern after consuming this char
        let (_, end2) = match_pattern(str, pos, pat, pat_pos + 2)
        if end2 >= 0 {
          return (pos - str_pos, end2)
        }
      }
      return (-1, -1)
    } else {
      // + means 1 or more
      let mut pos = str_pos
      let mut matched = 0

      while pos < str_len {
        let ch = str[pos]
        let matches = if is_class {
          matches_class(ch, pat[pat_pos + 1])
        } else if pat_char == '.' {
          true
        } else {
          ch == pat_char
        }

        if !matches {
          break
        }
        pos = pos + 1
        matched = matched + 1

        // After at least 1 match, try matching rest of pattern
        if matched >= 1 {
          let (_, end2) = match_pattern(str, pos, pat, pat_pos + 2)
          if end2 >= 0 {
            return (pos - str_pos, end2)
          }
        }
      }

      if matched >= 1 {
        // Consumed chars but couldn't match rest
        return (-1, -1)
      } else {
        // Didn't match even once (+ requires at least 1)
        return (-1, -1)
      }
    }
  }

  // No quantifier - match single character
  if str_pos >= str_len {
    return (-1, -1) // End of string but pattern remains
  }

  let pat_char = pat[pat_pos]
  let ch = str[str_pos]

  let matches = if pat_char == '%' && pat_pos + 1 < pat_len {
    // Character class
    matches_class(ch, pat[pat_pos + 1])
  } else if pat_char == '.' {
    // Wildcard - matches any character
    true
  } else {
    // Literal character
    ch == pat_char
  }

  if !matches {
    return (-1, -1)
  }

  // Character matched, continue with rest of pattern
  let advance = if pat_char == '%' { 2 } else { 1 }
  let (rest_len, end_pos) = match_pattern(
    str,
    str_pos + 1,
    pat,
    pat_pos + advance,
  )
  if rest_len < 0 {
    return (-1, -1)
  }

  (1 + rest_len, end_pos)
}

///|
/// string.find(s, pattern, init) - Find substring or pattern
pub fn string_find(
  s : @value.TValue,
  pattern : @value.TValue,
  init? : Int32,
) -> (Int32, Int32) raise StdlibError {
  match (s, pattern) {
    (@value.TValue::String(str), @value.TValue::String(pat)) => {
      let start_pos = match init {
        Some(i) => if i > 0 { i - 1 } else { 0 } // Lua 1-based to 0-based
        None => 0
      }

      let str_len = str.length()
      let pat_len = pat.length()

      // Check for anchors
      let anchor_start = pat_len > 0 && pat[0] == '^'
      let anchor_end = pat_len > 0 && pat[pat_len - 1] == '$'

      let search_pat = if anchor_start { pat[1:].to_owned() } else { pat }
      let search_pat_final = if anchor_end && search_pat.length() > 0 {
        search_pat[:search_pat.length() - 1].to_owned()
      } else {
        search_pat
      }

      // If anchored at start, only try position start_pos
      if anchor_start {
        let (matched_len, end_pos) = match_pattern(
          str, start_pos, search_pat_final, 0,
        )
        if matched_len >= 0 {
          // If anchored at end, check that we matched to the end
          if anchor_end {
            if end_pos == str_len {
              return (start_pos + 1, end_pos) // Lua 1-based
            } else {
              return (0, 0) // Didn't match to end
            }
          }
          return (start_pos + 1, end_pos) // Lua 1-based
        }
        return (0, 0)
      }

      // Try matching at each position
      for i = start_pos; i < str_len; i = i + 1 {
        let (matched_len, end_pos) = match_pattern(str, i, search_pat_final, 0)
        if matched_len >= 0 {
          // If anchored at end, check that we matched to the end
          if anchor_end {
            if end_pos == str_len {
              return (i + 1, end_pos) // Lua 1-based
            }
          } else {
            return (i + 1, end_pos) // Lua 1-based
          }
        }
      }

      // Not found
      (0, 0)
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.find",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.gsub(s, pattern, repl) - Global substitution
/// Simplified version: plain string replacement only
pub fn string_gsub(
  s : @value.TValue,
  pattern : @value.TValue,
  repl : @value.TValue,
) -> (String, Int32) raise StdlibError {
  match (s, pattern, repl) {
    (
      @value.TValue::String(str),
      @value.TValue::String(pat),
      @value.TValue::String(replacement),
    ) => {
      let mut result = ""
      let mut i = 0
      let mut count = 0
      let str_len = str.length()
      let pat_len = pat.length()

      if pat_len == 0 {
        return (str, 0) // Empty pattern matches nothing
      }

      while i < str_len {
        // Check if pattern matches at position i
        let mut matches = true
        if i + pat_len > str_len {
          matches = false
        } else {
          for j = 0; j < pat_len; j = j + 1 {
            if str[i + j] != pat[j] {
              matches = false
              break
            }
          }
        }

        if matches {
          result = result + replacement
          i = i + pat_len
          count = count + 1
        } else {
          result = result + str[i].to_int().unsafe_to_char().to_string()
          i = i + 1
        }
      }

      (result, count)
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.gsub",
        expected="string",
        actual=type_(s),
      )
  }
}

///|
/// string.format(fmt, ...) - Format string
/// Very simplified version: only supports %s (string) and %d (integer)
pub fn string_format(
  fmt : @value.TValue,
  args : Array[@value.TValue],
) -> String raise StdlibError {
  match fmt {
    @value.TValue::String(format_str) => {
      let mut result = ""
      let mut arg_index = 0
      let mut i = 0
      let len = format_str.length()

      while i < len {
        if format_str[i] == 37 { // '%' character
          if i + 1 < len {
            let spec = format_str[i + 1]
            if spec == 115 { // 's' - string
              if arg_index < args.length() {
                result = result + tostring(args[arg_index])
                arg_index = arg_index + 1
              }
              i = i + 2
              continue
            } else if spec == 100 { // 'd' - decimal integer
              if arg_index < args.length() {
                let val = args[arg_index].to_integer() catch {
                  _ =>
                    raise StdlibError::TypeMismatch(
                      func="string.format",
                      expected="number",
                      actual=type_(args[arg_index]),
                    )
                }
                result = result + val.to_string()
                arg_index = arg_index + 1
              }
              i = i + 2
              continue
            }
          }
        }
        result = result + format_str[i].to_int().unsafe_to_char().to_string()
        i = i + 1
      }
      result
    }
    _ =>
      raise StdlibError::TypeMismatch(
        func="string.format",
        expected="string",
        actual=type_(fmt),
      )
  }
}

///|
/// Math library functions (advanced)

///|
/// math.sin(x) - Sine function
/// Note: Simplified stub - MoonBit doesn't expose trig functions yet
pub fn math_sin(x : @value.TValue) -> @value.TValue raise StdlibError {
  let _num = x.to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.sin",
        expected="number",
        actual=type_(x),
      )
  }
  // TODO: Implement sin when MoonBit exposes math functions
  @value.TValue::number(0.0) // Stub
}

///|
/// math.cos(x) - Cosine function
/// Note: Simplified stub - MoonBit doesn't expose trig functions yet
pub fn math_cos(x : @value.TValue) -> @value.TValue raise StdlibError {
  let _num = x.to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.cos",
        expected="number",
        actual=type_(x),
      )
  }
  // TODO: Implement cos when MoonBit exposes math functions
  @value.TValue::number(1.0) // Stub
}

///|
/// math.log(x, base) - Logarithm
/// Note: Simplified stub - MoonBit doesn't expose log functions yet
pub fn math_log(
  x : @value.TValue,
  base? : @value.TValue,
) -> @value.TValue raise StdlibError {
  let num = x.to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.log",
        expected="number",
        actual=type_(x),
      )
  }

  if num <= 0.0 {
    raise StdlibError::InvalidArgument(
      func="math.log",
      arg=1,
      message="non-positive number",
    )
  }

  match base {
    Some(b) => {
      let _base_num = b.to_number() catch {
        _ =>
          raise StdlibError::TypeMismatch(
            func="math.log",
            expected="number",
            actual=type_(b),
          )
      }
      // TODO: Implement log with base when MoonBit exposes log functions
      @value.TValue::number(1.0) // Stub
    }
    None => @value.TValue::number(1.0) // Stub - natural log (base e)
  }
}

///|
/// math.min(...) - Minimum value
pub fn math_min(
  values : Array[@value.TValue],
) -> @value.TValue raise StdlibError {
  if values.length() == 0 {
    raise StdlibError::InvalidArgument(
      func="math.min",
      arg=1,
      message="no values provided",
    )
  }

  let mut min_val = values[0].to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.min",
        expected="number",
        actual=type_(values[0]),
      )
  }

  for i = 1; i < values.length(); i = i + 1 {
    let val = values[i].to_number() catch {
      _ =>
        raise StdlibError::TypeMismatch(
          func="math.min",
          expected="number",
          actual=type_(values[i]),
        )
    }
    if val < min_val {
      min_val = val
    }
  }

  @value.TValue::number(min_val)
}

///|
/// math.max(...) - Maximum value
pub fn math_max(
  values : Array[@value.TValue],
) -> @value.TValue raise StdlibError {
  if values.length() == 0 {
    raise StdlibError::InvalidArgument(
      func="math.max",
      arg=1,
      message="no values provided",
    )
  }

  let mut max_val = values[0].to_number() catch {
    _ =>
      raise StdlibError::TypeMismatch(
        func="math.max",
        expected="number",
        actual=type_(values[0]),
      )
  }

  for i = 1; i < values.length(); i = i + 1 {
    let val = values[i].to_number() catch {
      _ =>
        raise StdlibError::TypeMismatch(
          func="math.max",
          expected="number",
          actual=type_(values[i]),
        )
    }
    if val > max_val {
      max_val = val
    }
  }

  @value.TValue::number(max_val)
}

///|
/// math.random(m, n) - Random number
/// Simplified: uses a basic linear congruential generator
pub fn math_random(
  m? : @value.TValue,
  n? : @value.TValue,
  seed : Int32,
) -> (@value.TValue, Int32) raise StdlibError {
  // Simple LCG: next = (a * seed + c) mod m
  let a = 1103515245
  let c = 12345
  let modulus = 1073741824 // 2^30 (reduced to fit in Int)
  let next_seed = (a * seed + c) % modulus
  let random_float = next_seed.to_double() / modulus.to_double()

  match (m, n) {
    (None, None) =>
      // random() returns float in [0, 1)
      (@value.TValue::number(random_float), next_seed)
    (Some(m_val), None) => {
      // random(m) returns integer in [1, m]
      let m_int = m_val.to_integer() catch {
        _ =>
          raise StdlibError::TypeMismatch(
            func="math.random",
            expected="number",
            actual=type_(m_val),
          )
      }
      let result = 1L + (random_float * m_int.to_double()).to_int64()
      (@value.TValue::integer(result), next_seed)
    }
    (Some(m_val), Some(n_val)) => {
      // random(m, n) returns integer in [m, n]
      let m_int = m_val.to_integer() catch {
        _ =>
          raise StdlibError::TypeMismatch(
            func="math.random",
            expected="number",
            actual=type_(m_val),
          )
      }
      let n_int = n_val.to_integer() catch {
        _ =>
          raise StdlibError::TypeMismatch(
            func="math.random",
            expected="number",
            actual=type_(n_val),
          )
      }
      let range = (n_int - m_int + 1L).to_double()
      let result = m_int + (random_float * range).to_int64()
      (@value.TValue::integer(result), next_seed)
    }
    _ =>
      raise StdlibError::InvalidArgument(
        func="math.random",
        arg=1,
        message="invalid arguments",
      )
  }
}

///|
/// Register all standard library functions into a Lua state
pub fn register_stdlib(state : @state.LuaState) -> Unit {
  // Register native function values for standard library functions
  state.set_global("print", @value.TValue::native_function("print"))
  state.set_global("type", @value.TValue::native_function("type"))
  state.set_global("tonumber", @value.TValue::native_function("tonumber"))
  state.set_global("tostring", @value.TValue::native_function("tostring"))
  state.set_global("assert", @value.TValue::native_function("assert"))
  state.set_global("error", @value.TValue::native_function("error"))
  state.set_global("pcall", @value.TValue::native_function("pcall"))
  state.set_global("xpcall", @value.TValue::native_function("xpcall"))
  state.set_global("select", @value.TValue::native_function("select"))

  // Garbage collection (stub - MoonBit handles GC automatically)
  state.set_global(
    "collectgarbage",
    @value.TValue::native_function("collectgarbage"),
  )

  // File loading functions
  state.set_global("dofile", @value.TValue::native_function("dofile"))
  state.set_global("loadfile", @value.TValue::native_function("loadfile"))

  // Version string
  state.set_global("_VERSION", @value.TValue::string("Lua 5.4"))

  // Dynamic code compilation
  state.set_global("load", @value.TValue::native_function("load"))

  // Raw table access functions (bypass metatables)
  state.set_global("rawget", @value.TValue::native_function("rawget"))
  state.set_global("rawset", @value.TValue::native_function("rawset"))
  state.set_global("rawequal", @value.TValue::native_function("rawequal"))
  state.set_global("rawlen", @value.TValue::native_function("rawlen"))

  // Metatable functions
  state.set_global(
    "setmetatable",
    @value.TValue::native_function("setmetatable"),
  )
  state.set_global(
    "getmetatable",
    @value.TValue::native_function("getmetatable"),
  )

  // Iteration functions
  state.set_global("next", @value.TValue::native_function("next"))
  state.set_global("pairs", @value.TValue::native_function("pairs"))
  state.set_global("ipairs", @value.TValue::native_function("ipairs"))

  // Create math library table
  let math_table = @value.Table::new()

  // Math constants
  math_table.set_string("pi", @value.TValue::number(3.14159265358979323846))
  math_table.set_string("huge", @value.TValue::number(1.0 / 0.0)) // infinity
  math_table.set_string(
    "maxinteger",
    @value.TValue::integer(9223372036854775807L),
  ) // 2^63 - 1
  math_table.set_string(
    "mininteger",
    @value.TValue::integer(-9223372036854775808L),
  ) // -2^63

  // Math functions
  math_table.set_string("abs", @value.TValue::native_function("math.abs"))
  math_table.set_string("floor", @value.TValue::native_function("math.floor"))
  math_table.set_string("ceil", @value.TValue::native_function("math.ceil"))
  math_table.set_string("min", @value.TValue::native_function("math.min"))
  math_table.set_string("max", @value.TValue::native_function("math.max"))
  math_table.set_string("sqrt", @value.TValue::native_function("math.sqrt"))
  math_table.set_string("sin", @value.TValue::native_function("math.sin"))
  math_table.set_string("cos", @value.TValue::native_function("math.cos"))
  math_table.set_string("tan", @value.TValue::native_function("math.tan"))
  math_table.set_string("asin", @value.TValue::native_function("math.asin"))
  math_table.set_string("acos", @value.TValue::native_function("math.acos"))
  math_table.set_string("atan", @value.TValue::native_function("math.atan"))
  math_table.set_string("exp", @value.TValue::native_function("math.exp"))
  math_table.set_string("log", @value.TValue::native_function("math.log"))
  math_table.set_string("deg", @value.TValue::native_function("math.deg"))
  math_table.set_string("rad", @value.TValue::native_function("math.rad"))
  math_table.set_string("type", @value.TValue::native_function("math.type"))

  state.set_global("math", @value.TValue::table(math_table))

  // Create table library table
  let table_table = @value.Table::new()
  table_table.set_string(
    "insert",
    @value.TValue::native_function("table.insert"),
  )
  table_table.set_string(
    "remove",
    @value.TValue::native_function("table.remove"),
  )
  table_table.set_string(
    "concat",
    @value.TValue::native_function("table.concat"),
  )
  table_table.set_string("sort", @value.TValue::native_function("table.sort"))
  table_table.set_string("pack", @value.TValue::native_function("table.pack"))
  table_table.set_string(
    "unpack",
    @value.TValue::native_function("table.unpack"),
  )

  state.set_global("table", @value.TValue::table(table_table))

  // Create string library table
  let string_table = @value.Table::new()
  string_table.set_string("len", @value.TValue::native_function("string.len"))
  string_table.set_string("sub", @value.TValue::native_function("string.sub"))
  string_table.set_string(
    "upper",
    @value.TValue::native_function("string.upper"),
  )
  string_table.set_string(
    "lower",
    @value.TValue::native_function("string.lower"),
  )
  string_table.set_string("find", @value.TValue::native_function("string.find"))
  string_table.set_string("gsub", @value.TValue::native_function("string.gsub"))
  string_table.set_string(
    "format",
    @value.TValue::native_function("string.format"),
  )
  string_table.set_string("rep", @value.TValue::native_function("string.rep"))
  string_table.set_string(
    "reverse",
    @value.TValue::native_function("string.reverse"),
  )
  string_table.set_string("byte", @value.TValue::native_function("string.byte"))
  string_table.set_string("char", @value.TValue::native_function("string.char"))

  state.set_global("string", @value.TValue::table(string_table))

  // Create package library table for require() system
  let package_table = @value.Table::new()

  // package.loaded - table of already loaded modules
  let loaded_table = @value.Table::new()
  // Pre-populate with standard libraries
  loaded_table.set_string("string", @value.TValue::table(string_table))
  loaded_table.set_string("table", @value.TValue::table(table_table))
  loaded_table.set_string("math", @value.TValue::table(math_table))
  // Create stub tables for other standard libraries
  let io_table = @value.Table::new()

  // Create stdout/stderr/stdin stubs
  // These are tables with a write method
  let stdout_table = @value.Table::new()
  stdout_table.set_string(
    "write",
    @value.TValue::native_function("io.stdout.write"),
  )
  io_table.set_string("stdout", @value.TValue::table(stdout_table))

  let stderr_table = @value.Table::new()
  stderr_table.set_string(
    "write",
    @value.TValue::native_function("io.stderr.write"),
  )
  io_table.set_string("stderr", @value.TValue::table(stderr_table))

  let stdin_table = @value.Table::new()
  io_table.set_string("stdin", @value.TValue::table(stdin_table))

  // io.write - write to stdout
  io_table.set_string("write", @value.TValue::native_function("io.write"))

  loaded_table.set_string("io", @value.TValue::table(io_table))
  let os_table = @value.Table::new()

  // Add os module functions (mostly stubs)
  os_table.set_string("clock", @value.TValue::native_function("os.clock"))
  os_table.set_string("date", @value.TValue::native_function("os.date"))
  os_table.set_string("difftime", @value.TValue::native_function("os.difftime"))
  os_table.set_string("execute", @value.TValue::native_function("os.execute"))
  os_table.set_string("exit", @value.TValue::native_function("os.exit"))
  os_table.set_string("getenv", @value.TValue::native_function("os.getenv"))
  os_table.set_string("remove", @value.TValue::native_function("os.remove"))
  os_table.set_string("rename", @value.TValue::native_function("os.rename"))
  os_table.set_string(
    "setlocale",
    @value.TValue::native_function("os.setlocale"),
  )
  os_table.set_string("time", @value.TValue::native_function("os.time"))
  os_table.set_string("tmpname", @value.TValue::native_function("os.tmpname"))

  loaded_table.set_string("os", @value.TValue::table(os_table))
  let coroutine_table = @value.Table::new()

  // Add coroutine module functions (all stubs - coroutines not supported)
  coroutine_table.set_string(
    "create",
    @value.TValue::native_function("coroutine.create"),
  )
  coroutine_table.set_string(
    "resume",
    @value.TValue::native_function("coroutine.resume"),
  )
  coroutine_table.set_string(
    "running",
    @value.TValue::native_function("coroutine.running"),
  )
  coroutine_table.set_string(
    "status",
    @value.TValue::native_function("coroutine.status"),
  )
  coroutine_table.set_string(
    "wrap",
    @value.TValue::native_function("coroutine.wrap"),
  )
  coroutine_table.set_string(
    "yield",
    @value.TValue::native_function("coroutine.yield"),
  )
  coroutine_table.set_string(
    "isyieldable",
    @value.TValue::native_function("coroutine.isyieldable"),
  )
  coroutine_table.set_string(
    "close",
    @value.TValue::native_function("coroutine.close"),
  )

  loaded_table.set_string("coroutine", @value.TValue::table(coroutine_table))
  let debug_table = @value.Table::new()

  // Add debug module functions (mostly stubs)
  debug_table.set_string(
    "getinfo",
    @value.TValue::native_function("debug.getinfo"),
  )
  debug_table.set_string(
    "sethook",
    @value.TValue::native_function("debug.sethook"),
  )
  debug_table.set_string(
    "getlocal",
    @value.TValue::native_function("debug.getlocal"),
  )
  debug_table.set_string(
    "setlocal",
    @value.TValue::native_function("debug.setlocal"),
  )
  debug_table.set_string(
    "getupvalue",
    @value.TValue::native_function("debug.getupvalue"),
  )
  debug_table.set_string(
    "setupvalue",
    @value.TValue::native_function("debug.setupvalue"),
  )
  debug_table.set_string(
    "upvalueid",
    @value.TValue::native_function("debug.upvalueid"),
  )
  debug_table.set_string(
    "upvaluejoin",
    @value.TValue::native_function("debug.upvaluejoin"),
  )
  debug_table.set_string(
    "traceback",
    @value.TValue::native_function("debug.traceback"),
  )
  debug_table.set_string(
    "getmetatable",
    @value.TValue::native_function("debug.getmetatable"),
  )
  debug_table.set_string(
    "setmetatable",
    @value.TValue::native_function("debug.setmetatable"),
  )
  debug_table.set_string(
    "getuservalue",
    @value.TValue::native_function("debug.getuservalue"),
  )
  debug_table.set_string(
    "setuservalue",
    @value.TValue::native_function("debug.setuservalue"),
  )
  debug_table.set_string(
    "gethook",
    @value.TValue::native_function("debug.gethook"),
  )
  debug_table.set_string(
    "getregistry",
    @value.TValue::native_function("debug.getregistry"),
  )

  loaded_table.set_string("debug", @value.TValue::table(debug_table))

  package_table.set_string("loaded", @value.TValue::table(loaded_table))

  // package.preload - table of preload functions
  let preload_table = @value.Table::new()
  package_table.set_string("preload", @value.TValue::table(preload_table))

  // package.path - search path for Lua modules
  package_table.set_string(
    "path",
    @value.TValue::string("./?.lua;./?/init.lua"),
  )

  // package.cpath - search path for C modules (not supported, but provide it)
  package_table.set_string("cpath", @value.TValue::string(""))

  // package.config - directory separator and other config
  // Format: dir_sep \n template_sep \n substitution_point \n executable_dir \n ignore_mark
  package_table.set_string("config", @value.TValue::string("/\n;\n?\n!\n-"))

  // package.searchpath - search for a module in path
  package_table.set_string(
    "searchpath",
    @value.TValue::native_function("package.searchpath"),
  )

  state.set_global("package", @value.TValue::table(package_table))

  // Register require() function
  state.set_global("require", @value.TValue::native_function("require"))

  // Register stub tables as globals
  state.set_global("io", @value.TValue::table(io_table))
  state.set_global("os", @value.TValue::table(os_table))
  state.set_global("coroutine", @value.TValue::table(coroutine_table))
  state.set_global("debug", @value.TValue::table(debug_table))

  // Create _G (global environment table) with metatable for live proxy
  let g_table = @value.Table::new()
  let g_metatable = @value.Table::new()
  g_metatable.set_string("__index", @value.TValue::native_function("_G__index"))
  g_metatable.set_string(
    "__newindex",
    @value.TValue::native_function("_G__newindex"),
  )
  g_table.set_metatable(@value.TValue::table(g_metatable))
  state.set_global("_G", @value.TValue::table(g_table))
}
