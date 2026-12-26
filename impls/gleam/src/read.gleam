import eval.{type MalValue}
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/pair
import gleam/regexp
import gleam/result
import gleam/string

pub type Error {
  SyntaxError(message: String)
}

pub fn read(line: String) -> Result(MalValue, Error) {
  line |> tokenize |> read_form |> result.map(pair.first)
}

fn tokenize(line: String) -> List(String) {
  let assert Ok(pattern) =
    regexp.from_string(
      "[\\s,]*(~@|[\\[\\]{}()'`~^@]|\"(?:\\\\.|[^\\\\\"])*\"?|;.*|[^\\s\\[\\]{}('\"`,;)]*)",
    )

  use match <- list.filter_map(regexp.scan(pattern, line))
  use token <- result.try(list.first(match.submatches))
  option.to_result(token, Nil)
}

fn read_form(tokens: List(String)) -> Result(#(MalValue, List(String)), Error) {
  case tokens {
    [] -> Error(SyntaxError("end of input"))
    ["(", ..rest] -> read_list(rest)
    ["[", ..rest] -> read_vector(rest)
    ["{", ..rest] -> read_map(rest)
    ["\"" <> _ as token, ..rest] ->
      read_string(token) |> result.map(fn(value) { #(value, rest) })
    [":" <> _ as token, ..rest] ->
      read_keyword(token) |> result.map(fn(value) { #(value, rest) })
    [token, ..rest] ->
      read_int_or_symbol(token) |> result.map(fn(value) { #(value, rest) })
  }
}

fn accumulate_tokens(
  tokens: List(String),
  acc: List(MalValue),
  to: String,
  constructor: fn(List(MalValue)) -> MalValue,
) -> Result(#(MalValue, List(String)), Error) {
  case tokens {
    [] -> Error(SyntaxError("end of input"))
    [first, ..rest] if first == to -> Ok(#(constructor(list.reverse(acc)), rest))
    tokens -> {
      use #(value, rest) <- result.try(read_form(tokens))
      accumulate_tokens(rest, [value, ..acc], to, constructor)
    }
  }
}

fn read_list(tokens: List(String)) -> Result(#(MalValue, List(String)), Error) {
  accumulate_tokens(tokens, [], ")", eval.MalList)
}

fn read_vector(
  tokens: List(String),
) -> Result(#(MalValue, List(String)), Error) {
  accumulate_tokens(tokens, [], "]", eval.MalVector)
}

fn read_map(tokens: List(String)) -> Result(#(MalValue, List(String)), Error) {
  accumulate_tokens(tokens, [], "}", eval.MalMap)
}

fn read_keyword(token: String) -> Result(MalValue, Error) {
  let assert ":" <> keyword = token
  Ok(eval.MalString("\u{670}" <> keyword))
}

fn reduce_graphemes(graphemes: List(String)) -> Result(String, Error) {
  case graphemes {
    [] -> Ok("")
    ["\\", "\\", ..rest] ->
      reduce_graphemes(rest) |> result.map(fn(string) { "\\" <> string })
    ["\\", "\"", ..rest] ->
      reduce_graphemes(rest) |> result.map(fn(string) { "\"" <> string })
    ["\\", "n", ..rest] ->
      reduce_graphemes(rest)
      |> result.map(fn(string) { "\n" <> string })
    ["\\", ..] -> Error(SyntaxError("end of input"))
    [first, ..rest] ->
      reduce_graphemes(rest) |> result.map(fn(string) { first <> string })
  }
}

fn reduce_string(string: String) -> Result(String, Error) {
  reduce_graphemes(string.to_graphemes(string))
}

fn read_string(token: String) -> Result(MalValue, Error) {
  let assert Ok(quote_pattern) = regexp.from_string("^\"(.*)\"$")
  let matches = regexp.scan(quote_pattern, token)
  case matches {
    [] -> Error(SyntaxError("end of input"))
    [match, ..] -> {
      case match.submatches {
        [Some(value), ..] -> reduce_string(value) |> result.map(eval.MalString)
        _ -> Ok(eval.MalString(""))
      }
    }
  }
}

fn read_int_or_symbol(token: String) -> Result(MalValue, Error) {
  case int.parse(token) {
    Ok(value) -> Ok(eval.MalInt(value))
    Error(_) -> {
      Ok(eval.MalSymbol(token))
    }
  }
}
