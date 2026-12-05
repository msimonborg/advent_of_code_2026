import Aoc26

[input: input, part: part] = get_opts()

sort_fun = fn {_, freq1}, {_, freq2} ->
  case part do
    1 -> freq1 >= freq2
    2 -> freq1 <= freq2
  end
end

execute(fn ->
  input
  |> absolute_path()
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
  |> Enum.sort(sort_fun)
  |> Enum.take(3)
  |> Enum.reduce(1, fn {num, _}, acc -> String.to_integer(num) * acc end)
  |> report_result()
end)
