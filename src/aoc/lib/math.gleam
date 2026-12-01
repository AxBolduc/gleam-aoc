import gleam/list

pub fn sum_list(list: List(Int)) {
  list
  |> list.fold(0, fn(acc, i) { acc + i })
}
