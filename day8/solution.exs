import Aoc26

alias Aoc26.Password

[input: input, part: part] = get_opts()

offset =
  case part do
    1 -> 0
    2 -> 100_000_000_000_000
  end

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> Password.parse_params(offset: offset)
  |> Password.compute_password()
  |> then(fn {pw, _state} -> pw end)
  |> report_result()
end)
