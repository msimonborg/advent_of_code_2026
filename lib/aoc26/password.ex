defmodule Aoc26.Password do
  defmacrop is_n(n, length) do
    quote do
      unquote(n) * (unquote(n) + 1) >= unquote(length) * 2
    end
  end

  def parse_params(binary, opts \\ []) when is_binary(binary) do
    offset = Keyword.get(opts, :offset, 0)
    lines = String.split(binary, "\n")

    Enum.map(lines, fn
      <<"Seed: ", seed::binary>> -> seed
      <<"Password start: ", num::binary>> -> String.to_integer(num) + offset
      <<"Password length: ", num::binary>> -> String.to_integer(num)
    end)
    |> List.to_tuple()
  end

  def generate_password({seed, start, length}) do
    state = %{str: seed, strlen: String.length(seed), start: start, length: length}
    generate_password(1, state)
  end

  defp generate_password(_, %{strlen: strlen, start: start, length: length} = state)
       when strlen >= start + length - 1 do
    {String.slice(state.str, start - 1, length), state}
  end

  defp generate_password(n, state) do
    str = state.str

    pad =
      str
      |> String.slice(n - 1, n)
      |> String.reverse()

    state = %{state | str: str <> pad, strlen: state.strlen + n}

    generate_password(n + 1, state)
  end

  def compute_password({seed, start, length}, opts \\ []) do
    reverse = Keyword.get(opts, :reverse, false)

    seed_length = String.length(seed)
    minimum_total_length = start + length - seed_length - 1
    {n, sum} = nth_step(minimum_total_length)

    diff = sum + seed_length - start

    if diff > n do
      {password, state} = generate_password({seed, start, length})
      password = if reverse, do: String.reverse(password), else: password
      {password, state}
    else
      next_start = diff + n - (length - 1)
      compute_password({seed, next_start, length}, reverse: !reverse)
    end
  end

  def nth_step(length) do
    find_n(1, length)
  end

  defp find_n(n, length) when is_n(n, length), do: {n, sequence_sum(n)}
  defp find_n(n, length), do: find_n(n + 1, length)

  defp sequence_sum(n), do: trunc(n * (n + 1) / 2)
end
