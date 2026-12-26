import eval.{type MalValue}
import gleam/int
import gleam/list
import gleam/string
import read

pub fn print_readably(value: MalValue) -> String {
  case value {
    eval.MalNil -> "nil"
    eval.MalTrue -> "true"
    eval.MalFalse -> "false"
    eval.MalInt(value) -> int.to_string(value)
    eval.MalString(value) ->
      case value {
        "\u{670}" <> keyword -> ":" <> keyword
        _ ->
          "\""
          <> {
            value
            |> string.replace("\\", "\\\\")
            |> string.replace("\"", "\\\"")
            |> string.replace("\n", "\\n")
          }
          <> "\""
      }
    eval.MalList(values) ->
      values
      |> list.map(print_readably)
      |> fn(s) { "(" <> string.join(s, " ") <> ")" }
    eval.MalVector(values) ->
      values
      |> list.map(print_readably)
      |> fn(s) { "[" <> string.join(s, " ") <> "]" }
    eval.MalMap(values) ->
      values
      |> list.map(print_readably)
      |> fn(s) { "{" <> string.join(s, " ") <> "}" }
    eval.MalSymbol(name) -> name
  }
}

pub fn print_syntax_error(error: read.Error) -> String {
  error.message
}

pub fn print_runtime_error(error: eval.Error) -> String {
  error.message
}
