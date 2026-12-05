import Aoc26

alias Aoc26.Forest

[input: input, part: part] = get_opts()

rotation = Forest.rotation(part: part)

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n-\n")
  |> Enum.each(fn forest_map ->
    forest_map
    |> Forest.scan(rotation: rotation)
    |> then(&Enum.count(&1.squares))
    |> report_result()
  end)
end)
