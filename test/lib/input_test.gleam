import aoc/lib/input

const test_input =
  "100
  200
  300
  400

  500
  600"

pub fn split_input_by_line_test() {
  let expected = ["100", "200", "300", "400", "", "500", "600"]

  let lines = input.split_input_by_line(test_input)

  assert lines == expected
}

pub fn chunk_lines_by_blank_line_test() {
  let expected = [
    ["600", "500"],
    [
      "400",
      "300",
      "200",
      "100",
    ],
  ]

  let chunks =
    test_input
    |> input.split_input_by_line()
    |> input.chunk_lines_by_blank_line()

  assert chunks == expected
}
