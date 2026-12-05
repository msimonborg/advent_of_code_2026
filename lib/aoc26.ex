defmodule Aoc26 do
  defmacro absolute_path(filename) do
    quote do
      Path.join(__DIR__, unquote(filename))
    end
  end

  defmacrop inputs do
    quote do
      ["input.txt", "example.txt"]
    end
  end

  defmacrop parts do
    quote do
      [1, 2]
    end
  end

  def get_opts do
    {opts, _, _} = OptionParser.parse_head(System.argv(), switches: switches())

    case opts[:input] do
      input when input in inputs() -> :noop
      nil -> raise("missing required `--input` argument")
      bad_input -> raise("input must be one of #{Macro.to_string(inputs())}, got #{bad_input}")
    end

    case opts[:part] do
      part when part in parts() -> :noop
      nil -> raise("missing required `--part` argument")
      bad_part -> raise("part must be one of #{Macro.to_string(parts())}, got #{bad_part}")
    end

    opts
  end

  defp switches, do: [input: :string, part: :integer]

  def execute(fun) do
    start = time_now()
    fun.()
    finish = time_now()
    performance_report(start, finish)
  end

  def time_now, do: DateTime.utc_now() |> DateTime.to_unix(:millisecond)

  def performance_report(start, finish) do
    IO.puts("time elapsed: #{finish - start} ms")
  end
end
