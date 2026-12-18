defmodule Aoc26.Mainboard.Repair do
  alias Aoc26.Mainboard
  alias Mainboard.Repair.{Simple, Complex}

  defmacro is_repaired(tile) do
    quote do
      length(unquote(tile)) == 1
    end
  end

  defmacro is_mode(mode) do
    quote do
      unquote(mode) in [:simple, :complex]
    end
  end

  defmacro obstruction, do: quote(do: ~c"#")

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
      import Aoc26.Mainboard.Repair, except: [repair: 2]
    end
  end

  def repair(%Mainboard{} = mainboard, :simple), do: Simple.repair(mainboard)
  def repair(%Mainboard{} = mainboard, :complex), do: Complex.repair(mainboard)
end
