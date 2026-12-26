pub type MalValue {
  MalNil
  MalTrue
  MalFalse
  MalInt(Int)
  MalString(String)
  MalList(List(MalValue))
  MalVector(List(MalValue))
  MalMap(List(MalValue))
  MalSymbol(String)
}

pub type Error {
  Error(message: String)
}
