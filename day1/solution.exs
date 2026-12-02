{[input: input], _, _} = OptionParser.parse_head(System.argv(), switches: [input: :string])

input
|> File.read!()
|> String.split("\n")
# Enum has a `frequencies/1` function but this is a custom implementation
|> Enum.reduce(%{}, fn num, acc ->
  freq =
    case acc[num] do
      nil -> 1
      freq when is_integer(freq) -> freq + 1
    end

  Map.put(acc, num, freq)
end)
# Parts 1 and 2 can be solved by switching between `<=` and `>=` in the function below
|> Enum.sort(fn {_, freq1}, {_, freq2} -> freq1 >= freq2 end)
|> Enum.take(3)
|> Enum.reduce(1, fn {num, _}, acc -> String.to_integer(num) * acc end)
|> IO.puts()
