defmodule Aoc26.Microwave do
  defmacrop is_cook_time(time) do
    quote do
      is_integer(unquote(time)) and unquote(time) >= 0
    end
  end

  @doc """
  Receives a button input and dispatches to the appropriate function with the correct values.

      iex> press_button(0, "[9]")
      9

      iex> press_button(9, "[8]")
      98

      iex> press_button(0, "[*9]")
      0

      iex> press_button(123, "[*9]")
      1107

      iex> press_button(118, "[/7]")
      16

      iex> press_button(16, "[/7]")
      2

      iex> press_button(101, "[1->8]")
      808

      iex> press_button(303, "[1->8]")
      303

      iex> press_button(123, "[oct]")
      173

      iex> press_button(34, "[bksp]")
      3

      iex> press_button(3, "[bksp]")
      0
  """
  def press_button(time, button) when is_cook_time(time) and is_binary(button) do
    time
    |> do_press_button(button)
    |> prevent_overload(time)
  end

  defp prevent_overload(new_time, old_time) when new_time > 9999, do: old_time
  defp prevent_overload(new_time, _old_time), do: new_time

  defp do_press_button(time, <<"[", num::binary-size(1), "]">>) do
    num = String.to_integer(num)
    app(time, num)
  end

  defp do_press_button(time, <<"[*", num::binary-size(1), "]">>) do
    num = String.to_integer(num)
    mult(time, num)
  end

  defp do_press_button(time, <<"[/", num::binary-size(1), "]">>) do
    num = String.to_integer(num)
    div(time, num)
  end

  defp do_press_button(time, <<"[", old_num::binary-size(1), "->", new_num::binary-size(1), "]">>) do
    old_num = String.to_integer(old_num)
    new_num = String.to_integer(new_num)
    replace(time, old_num, new_num)
  end

  defp do_press_button(time, "[oct]"), do: oct(time)
  defp do_press_button(time, "[bksp]"), do: bksp(time)

  @doc """
  [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is
  replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would
  change the value to 3, and pushing it a second time would change the value to 33.

      iex> app(0, 3)
      3

      iex> app(3, 3)
      33

      iex> app(33, 4)
      334
  """
  def app(time, num) when is_cook_time(time) and is_cook_time(num), do: time * 10 + num

  @doc """
  [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0,
  pushing [*11] once would leave the value as 0; if the screen currently shows 123,
  pushing [*11] would change the value to 1353.

      iex> mult(0, 11)
      0

      iex> mult(123, 11)
      1353
  """
  def mult(time, num) when is_cook_time(time) and is_cook_time(num), do: time * num

  @doc """
  [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen
  currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows
  0, pushing [0->8] would change the value to 8.

      iex> replace(101, 1, 8)
      808

      iex> replace(0, 0, 8)
      8

      iex> replace(101, 2, 8)
      101
  """
  def replace(time, old_num, new_num)
      when is_cook_time(time) and is_cook_time(old_num) and is_cook_time(new_num) do
    time
    |> Integer.digits()
    |> Enum.map(fn num -> if num == old_num, do: new_num, else: num end)
    |> Integer.undigits()
  end

  @doc """
  [oct]: When pressed, replaces the displayed value with the digits of its octal representation.
  If the screen currently shows 123, pushing [oct] would change the value to 173; pushing
  [oct] a second time would change the value to 255.

      iex> oct(123)
      173

      iex> oct(173)
      255
  """
  def oct(time) when is_cook_time(time) do
    time
    |> Integer.digits(8)
    |> Integer.undigits()
  end

  @doc """
  [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value
  only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing
  [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0,
  and pushing [bksp] again would leave the value as 0.

      iex> bksp(269)
      26

      iex> bksp(26)
      2

      iex> bksp(2)
      0

      iex> bksp(0)
      0
  """
  def bksp(time) when is_cook_time(time), do: div(time, 10)
end
