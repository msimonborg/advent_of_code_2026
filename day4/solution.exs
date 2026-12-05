import Aoc26

alias Aoc26.Barcode

[input: input, part: part] = get_opts()

execute(fn ->
  input
  |> absolute_path()
  |> File.read!()
  |> String.split("\n")
  |> then(fn input -> if part == 2, do: [Enum.join(input)], else: input end)
  |> Enum.reduce(0, fn barcode, acc ->
    barcode
    |> Barcode.reprint_instructions()
    |> length()
    |> then(fn len -> len + acc end)
  end)
  |> report_result()
end)
