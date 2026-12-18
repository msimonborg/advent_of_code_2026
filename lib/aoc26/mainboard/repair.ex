defmodule Aoc26.Mainboard.Repair do
  alias Aoc26.Mainboard
  alias Mainboard.Repair.Simple

  defmacro is_repaired(tile) do
    quote do
      length(unquote(tile)) == 1
    end
  end

  defmacro obstruction, do: quote(do: ~c"#")
  defmacro traces, do: quote(do: ~c"|-F7LJ")

  defmacro left_conns, do: quote(do: ~c"-J7")
  defmacro right_conns, do: quote(do: ~c"-FL")
  defmacro up_conns, do: quote(do: ~c"|LJ")
  defmacro down_conns, do: quote(do: ~c"|F7")

  defmacro anti_left_conns, do: quote(do: ~c"|FL#")
  defmacro anti_right_conns, do: quote(do: ~c"|J7#")
  defmacro anti_up_conns, do: quote(do: ~c"-F7#")
  defmacro anti_down_conns, do: quote(do: ~c"-JL#")

  defmacro __using__(_) do
    quote do
      require Aoc26.Mainboard.Repair
      import Aoc26.Mainboard.Repair, except: [repair: 1, repair: 2]
    end
  end

  def repair(mainboard_bin, mode \\ "s") when is_binary(mainboard_bin) do
    mainboard_bin
    |> String.split()
    |> Stream.with_index(fn line, i ->
      {i,
       line
       |> to_charlist()
       |> Enum.map(fn
         ?. -> traces()
         char -> [char]
       end)}
    end)
    |> Enum.into(%{})
    |> Mainboard.new()
    |> do_repair(mode)
  end

  defp do_repair(%Mainboard{} = mainboard, "s"), do: Simple.repair(mainboard)
end
