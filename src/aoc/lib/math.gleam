import gleam/list

pub fn sum_list(list: List(Int)) {
  list
  |> list.fold(0, fn(acc, i) { acc + i })
}

pub fn mult_list(list: List(Int)) {
  list
  |> list.fold(1, fn(acc, i) { acc * i })
}
