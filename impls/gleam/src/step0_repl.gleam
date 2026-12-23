import gleam/io
import in

fn read(in: t) -> t {
  in
}

fn eval(in: t) -> t {
  in
}

fn print(in: t) -> t {
  in
}

fn rep(line: t) -> t {
  line |> read |> eval |> print
}

fn main_loop() {
  io.print("user> ")
  case in.read_line() {
    Ok(line) -> {
      line |> rep |> io.print
      main_loop()
    }
    Error(err) -> echo err
  }
}

pub fn main() {
  main_loop()
}
