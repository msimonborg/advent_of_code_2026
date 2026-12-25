defmodule Aoc26.Mainboard.Repair.Complete do
  alias Aoc26.Mainboard.Repair

  use Repair

  defstruct grid: %{}, ends: %{}, lengths: %{}, work_list: [], rows: 0, cols: 0

  @type t :: %__MODULE__{
          grid: grid(),
          ends: ends(),
          lengths: lengths(),
          work_list: work_list(),
          rows: non_neg_integer(),
          cols: non_neg_integer()
        }

  @type grid :: %{optional(key()) => cell_state()}
  @type ends :: %{optional(key()) => key()}
  @type lengths :: %{optional(key()) => non_neg_integer()}
  @type work_list :: list(key())
  @type key :: non_neg_integer()
  @type cell_state :: 0..255

  @type diff :: {-1..1, -1..1}
  @type cell :: {non_neg_integer(), non_neg_integer()}
  @type width :: non_neg_integer()

  @type bit_mask :: 0..15
  @type dir :: 0..3
  @type dir_bit :: 1 | 2 | 4 | 8
  @type trace :: ?| | ?- | ?F | ?7 | ?L | ?J | ?.

  # Codes of the four possible directions
  @up 0
  @down 1
  @left 2
  @right 3

  # 8-bit cell state of four "no" edges (1111 = no, 0000 = yes)
  @wall_or_obstruction 240

  defguard is_dir(integer) when integer in 0..3
  defguard is_bit_mask(integer) when integer in 0..15
  defguard is_cell_state(integer) when integer in 0..255
  defguard is_trace(char) when char in ~c"|-JLF7."

  @spec get_cell_state(t(), cell()) :: cell_state()
  def get_cell_state(repair, cell) do
    key = key(cell, repair.cols)
    Map.get(repair.grid, key, 0)
  end

  @spec cell_state(yes_mask :: bit_mask(), no_mask :: bit_mask()) :: cell_state()
  def cell_state(yes_mask, no_mask) do
    no_mask
    |> Bitwise.bsl(4)
    |> Bitwise.bor(yes_mask)
  end

  @spec yes_mask(cell_state()) :: bit_mask()
  def yes_mask(cell_state) when is_cell_state(cell_state), do: Bitwise.band(cell_state, 15)

  @spec no_mask(cell_state()) :: bit_mask()
  def no_mask(cell_state) when is_cell_state(cell_state) do
    cell_state
    |> Bitwise.band(@wall_or_obstruction)
    |> Bitwise.bsr(4)
  end

  @spec edge_count(bit_mask()) :: 0..4
  def edge_count(bit_mask) when is_bit_mask(bit_mask), do: Integer.popcount(bit_mask)

  @spec known?(bit_mask() | cell_state()) :: boolean()
  def known?(15), do: true
  def known?(bit_mask) when is_bit_mask(bit_mask), do: edge_count(bit_mask) == 2
  def known?(cell_state) when is_cell_state(cell_state), do: Integer.popcount(cell_state) == 4

  @spec dir_set?(bit_mask(), dir()) :: boolean()
  def dir_set?(bit_mask, dir) when is_bit_mask(bit_mask) and is_dir(dir) do
    dir_bit = dir_bit(dir)
    Bitwise.band(bit_mask, dir_bit) == dir_bit
  end

  @spec set_dir(bit_mask(), dir()) :: {:ok, bit_mask()} | {:error, :full}
  def set_dir(bit_mask, dir) when is_bit_mask(bit_mask) and is_dir(dir) do
    if known?(bit_mask) do
      {:error, :full}
    else
      {:ok, Bitwise.bor(bit_mask, dir_bit(dir))}
    end
  end

  @spec opposite_mask(bit_mask()) :: {:ok, bit_mask()} | {:error, :unknown}
  def opposite_mask(bit_mask) do
    if known?(bit_mask) do
      {:ok, Bitwise.bxor(bit_mask, 15)}
    else
      {:error, :unknown}
    end
  end

  @spec key(cell(), width()) :: key()
  def key({row, col}, width), do: row * width + col

  @spec unkey(key(), width()) :: cell()
  def unkey(key, width) do
    col = rem(key, width)
    row = div(key, width)
    {row, col}
  end

  @spec dir_bit(dir()) :: dir_bit()
  def dir_bit(dir)
  def dir_bit(@up), do: 1
  def dir_bit(@down), do: 2
  def dir_bit(@left), do: 4
  def dir_bit(@right), do: 8

  @spec dir_diff(dir()) :: diff()
  def dir_diff(dir)
  def dir_diff(@up), do: {-1, 0}
  def dir_diff(@down), do: {1, 0}
  def dir_diff(@left), do: {0, -1}
  def dir_diff(@right), do: {0, 1}

  @spec diff_dir(diff()) :: dir()
  def diff_dir(diff)
  def diff_dir({-1, 0}), do: @up
  def diff_dir({1, 0}), do: @down
  def diff_dir({0, -1}), do: @left
  def diff_dir({0, 1}), do: @right

  @spec mask_to_trace(bit_mask()) :: trace()
  def mask_to_trace(bit_mask)
  def mask_to_trace(3), do: ?|
  def mask_to_trace(12), do: ?-
  def mask_to_trace(10), do: ?F
  def mask_to_trace(6), do: ?7
  def mask_to_trace(9), do: ?L
  def mask_to_trace(5), do: ?J
  def mask_to_trace(_), do: ?.

  @spec trace_to_mask(trace()) :: bit_mask()
  def trace_to_mask(trace)
  def trace_to_mask(?|), do: 3
  def trace_to_mask(?-), do: 12
  def trace_to_mask(?F), do: 10
  def trace_to_mask(?7), do: 6
  def trace_to_mask(?L), do: 9
  def trace_to_mask(?J), do: 5
  def trace_to_mask(?.), do: 0

  @spec trace_to_string(trace()) :: binary()
  def trace_to_string(char) when is_trace(char), do: <<char::utf8>>

  @spec mask_to_string(bit_mask()) :: binary()
  def mask_to_string(bit_mask) when is_bit_mask(bit_mask) do
    bit_mask
    |> mask_to_trace()
    |> trace_to_string()
  end

  @spec cell_state_to_string(cell_state()) :: binary()
  def cell_state_to_string(240), do: "#"

  def cell_state_to_string(cell_state) do
    cell_state
    |> yes_mask()
    |> mask_to_trace()
    |> trace_to_string()
  end
end
