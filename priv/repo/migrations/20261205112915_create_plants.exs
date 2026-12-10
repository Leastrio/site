defmodule Leastrio.Repo.Migrations.CreatePlants do
  use Ecto.Migration

  def change do
    create table(:plants) do
      add(:species, :string, null: false)
      add(:x, :float, null: false)
      add(:y, :float, null: false)
      add(:planted_at, :utc_datetime, null: false)
      add(:last_watered_at, :utc_datetime)
      add(:water_count, :integer, null: false, default: 0)
    end
  end
end
