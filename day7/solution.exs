import Aoc26
alias Aoc26.Shovel

[input: input, part: _part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> Shovel.read_instructions()
  |> Shovel.location()
  |> then(fn {x, y} -> "#{x},#{y}" end)
  |> report_result()
end)
