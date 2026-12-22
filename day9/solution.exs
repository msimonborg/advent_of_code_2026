import Aoc26

alias Aoc26.Mainboard

[input: input, part: part] = get_opts()

mode =
  case part do
    1 -> :simple
    2 -> :complete
  end

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n-\n")
  |> Enum.each(fn mainboard ->
    mainboard
    |> Mainboard.repair(mode)
    |> Mainboard.calculate_reprint_cost()
    |> then(fn {cost, _mainboard} -> report_result(cost) end)
  end)
end)
