defmodule Leastrio.Link do
  use Ecto.Schema
  import Ecto.Changeset

  schema "links" do
    field(:name, :string)
    field(:url, :string)
    field(:clicks, :integer, default: 0)

    timestamps(updated_at: false)
  end

  def changeset(link, attrs) do
    link
    |> cast(attrs, [:name, :url])
    |> validate_required([:name, :url])
    |> validate_format(:name, ~r/^[a-z0-9-]{1,40}$/, message: "use a-z, 0-9 and dashes")
    |> validate_format(:url, ~r{^https?://\S+$}, message: "must start with http:// or https://")
    |> validate_length(:url, max: 2000)
    |> unique_constraint(:name, message: "that name is taken")
  end
end
