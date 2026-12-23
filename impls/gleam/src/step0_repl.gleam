import gleam/io
import in

fn read(in: String) -> String {
  in
}

fn eval(in: String) -> String {
  in
}

fn print(in: String) -> String {
  in
}

fn rep(line: String) -> String {
  line |> read |> eval |> print
}

fn main_loop() {
  io.print("user> ")
  case in.read_line() {
    Ok(line) -> {
      echo line
      line |> rep |> io.print
      main_loop()
    }
    Error(err) -> echo err
  }
}

pub fn main() {
  main_loop()
}
