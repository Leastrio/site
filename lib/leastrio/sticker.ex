defmodule Leastrio.Sticker do
  use Ecto.Schema
  import Ecto.Changeset

  schema "stickers" do
    field :sticker, :string
    field :x, :float
    field :y, :float
    field :rot, :float
    field :scale, :float

    timestamps(updated_at: false)
  end

  def changeset(sticker, attrs) do
    attrs = attrs
      |> round_float("x", 1)
      |> round_float("y", 1)
      |> round_float("rot", 1)
      |> round_float("scale", 2)

    sticker
    |> cast(attrs, [
      :sticker,
      :x,
      :y,
      :rot,
      :scale
    ])
    |> validate_required([
      :sticker,
      :x,
      :y,
      :rot,
      :scale
    ])
    |> validate_number(:x, greater_than_or_equal_to: 0, less_than_or_equal_to: 100)
    |> validate_number(:y, greater_than_or_equal_to: 0, less_than_or_equal_to: 100)
    |> validate_number(:rot, greater_than_or_equal_to: -15, less_than_or_equal_to: 15)
    |> validate_number(:scale, greater_than_or_equal_to: 0.9, less_than_or_equal_to: 1.2)
    |> validate_length(:sticker, min: 1, max: 16)
    |> validate_change(:sticker, fn :sticker, value -> 
      graphemes = String.graphemes(value)
      cond do
        length(graphemes) != 1 -> [sticker: "must be exactly one emoji"]
        Regex.match?(~r/^\p{Emoji}+$/u, value) -> []
        true -> [sticker: "invalid emoji"]
      end
    end)
  end

  defp round_float(attrs, key, places) do
    update_in(attrs[key], fn
      n when is_float(n) -> Float.round(n, places)
      n when is_integer(n) -> Float.round(n * 1.0, places)
      n -> n
    end)
  end
end
