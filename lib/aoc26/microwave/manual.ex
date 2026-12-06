defmodule Aoc26.Microwave.Manual do
  alias Aoc26.Microwave

  defstruct buttons: [], cook_times: %{0 => []}

  @type t() :: %__MODULE__{
          buttons: list(button()),
          cook_times: %{non_neg_integer() => list(button())}
        }

  @type button() :: String.t()

  def new(buttons) when is_binary(buttons) do
    buttons
    |> String.split(" ")
    |> then(fn buttons -> %__MODULE__{buttons: buttons} end)
  end

  def find_all_cook_times(manual, max_length: 3) do
    %{buttons: buttons, cook_times: cook_times} = manual

    singles = for a <- buttons, do: [a]
    doubles = for a <- buttons, b <- buttons, do: [a, b]
    triples = for a <- buttons, b <- buttons, c <- buttons, do: [a, b, c]

    cook_times =
      [singles, doubles, triples]
      |> Stream.flat_map(& &1)
      |> Enum.reduce(cook_times, fn combo, cook_times ->
        cook_time = Enum.reduce(combo, 0, &Microwave.press_button(&2, &1))
        Map.put_new(cook_times, cook_time, combo)
      end)

    struct!(manual, cook_times: cook_times)
  end

  def find_all_cook_times(manual, max_length: :infinity) do
    %{buttons: buttons, cook_times: cook_times} = manual

    cook_times =
      Stream.unfold(cook_times, fn cook_times ->
        times = Map.keys(cook_times)

        new_cook_times =
          for b <- buttons,
              t <- times,
              r = Microwave.press_button(t, b),
              r != t,
              r not in times,
              into: %{},
              do: {r, cook_times[t] ++ [b]}

        if Enum.empty?(new_cook_times) do
          nil
        else
          {new_cook_times, Map.merge(cook_times, new_cook_times)}
        end
      end)
      |> Enum.reduce(&Map.merge(&1, &2))

    struct!(manual, cook_times: cook_times)
  end
end
