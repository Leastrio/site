defmodule Leastrio.Repo.Migrations.CreateLinks do
  use Ecto.Migration

  def change do
    create table(:links) do
      add(:name, :string, null: false)
      add(:url, :string, null: false)
      add(:clicks, :integer, null: false, default: 0)

      timestamps(updated_at: false)
    end

    create(unique_index(:links, [:name]))
  end
end
