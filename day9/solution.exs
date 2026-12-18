import Aoc26

alias Aoc26.Mainboard

[input: input, part: _part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n-\n")
  |> Enum.each(fn mainboard ->
    mainboard
    |> Mainboard.Repair.repair()
    |> Mainboard.calculate_reprint_cost()
    |> then(fn {cost, _mainboard} -> report_result(cost) end)
  end)
end)
