import Aoc26

alias Aoc26.{Microwave}

[input: input, part: part] = get_opts()

max_combo_length =
  case part do
    1 -> 3
    2 -> :infinity
  end

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> Microwave.Manual.new()
  |> Microwave.Manual.find_all_cook_times(max_length: max_combo_length)
  |> then(fn manual -> Enum.reduce(Map.keys(manual.cook_times), 0, &(&1 + &2)) end)
  |> report_result()
end)
