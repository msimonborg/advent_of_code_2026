import Aoc26
alias Aoc26.LightGrid

[input: input, part: part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n")
  |> Enum.reduce(%{}, &LightGrid.update_connections(&2, LightGrid.parse(&1)))
  |> LightGrid.new()
  |> LightGrid.build_grid!()
  |> then(fn light_grid ->
    samples = [{"1", {47, 30}}, {"2", {29, 59}}, {"3", {56, 35}}]

    case part do
      1 ->
        LightGrid.center_node(light_grid)

      2 ->
        {x, y} = LightGrid.find_coordinates(light_grid, samples, id: "2026")
        "#{x},#{y}"
    end
  end)
  |> report_result()
end)
