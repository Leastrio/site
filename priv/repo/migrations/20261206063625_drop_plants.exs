defmodule Leastrio.Repo.Migrations.DropPlants do
  use Ecto.Migration

  def up, do: drop_if_exists(table(:plants))
  def down, do: :ok
end
