defmodule Leastrio.Repo.Migrations.CreateCounters do
  use Ecto.Migration

  def change do
    create table(:counters, primary_key: false) do
      add(:key, :string, primary_key: true)
      add(:value, :integer, null: false, default: 0)
    end
  end
end
