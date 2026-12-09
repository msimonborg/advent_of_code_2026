import Aoc26
alias Aoc26.LightGrid

[input: input, part: _part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n")
  |> Enum.reduce(%{}, &LightGrid.update_connections(&2, LightGrid.parse(&1)))
  |> LightGrid.new()
  |> LightGrid.build_grid!()
  |> LightGrid.center_node()
  |> report_result()
end)
