defmodule Leastrio.Counter do
  use Ecto.Schema
  import Ecto.Query
  alias Leastrio.Repo

  @primary_key {:key, :string, autogenerate: false}
  schema "counters" do
    field(:value, :integer, default: 0)
  end

  def get(key) do
    Repo.one(from(c in __MODULE__, where: c.key == ^key, select: c.value)) || 0
  end

  def increment(key) do
    {1, [%{value: value}]} =
      Repo.insert_all(
        __MODULE__,
        [%{key: key, value: 1}],
        on_conflict: [inc: [value: 1]],
        conflict_target: :key,
        returning: [:value]
      )

    value
  end
end
