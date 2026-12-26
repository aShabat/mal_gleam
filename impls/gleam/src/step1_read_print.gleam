import eval.{type MalValue}
import gleam/io
import gleam/result
import in
import print
import read

type Error {
  SyntaxError(read.Error)
  RuntimeError(eval.Error)
}

fn read(line: String) -> Result(MalValue, Error) {
  read.read(line) |> result.map_error(SyntaxError)
}

fn eval(in: MalValue) -> Result(MalValue, Error) {
  Ok(in)
}

fn print(value: MalValue) -> String {
  print.print_readably(value)
}

fn rep(line: String) -> Result(String, Error) {
  line |> read |> result.try(eval) |> result.map(print)
}

fn main_loop() {
  io.print("user> ")
  case in.read_line() {
    Ok(line) -> {
      case rep(line) {
        Ok(out) -> io.println(out)
        Error(SyntaxError(error)) ->
          error |> print.print_syntax_error |> io.println_error
        Error(RuntimeError(error)) ->
          error |> print.print_runtime_error |> io.println_error
      }
      main_loop()
    }
    Error(err) -> echo err
  }
}

pub fn main() {
  main_loop()
}
