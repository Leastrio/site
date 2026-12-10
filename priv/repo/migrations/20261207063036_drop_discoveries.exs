defmodule Leastrio.Repo.Migrations.DropDiscoveries do
  use Ecto.Migration

  def up, do: drop_if_exists(table(:discoveries))
  def down, do: :ok
end
