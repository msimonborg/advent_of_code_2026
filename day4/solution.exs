import Aoc26

alias Aoc26.Barcode

[input: input, part: _part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n")
  |> Enum.reduce(0, fn barcode, acc ->
    barcode
    |> Barcode.reprint_instructions()
    |> length()
    |> then(fn len -> len + acc end)
  end)
  |> report_result()
end)
