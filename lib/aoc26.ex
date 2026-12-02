defmodule Aoc26 do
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
      nil -> raise("missing required `--input` argument")
      input when input in inputs() -> :noop
      input -> raise("input must be one of [input.txt, example.txt], got #{input}")
    end

    case opts[:part] do
      nil -> raise("missing required `--part` argument")
      part when part in parts() -> :noop
      part -> raise("part must be one of [1, 2], got #{part}")
    end

    opts
  end

  defp switches, do: [input: :string, part: :integer]
end
