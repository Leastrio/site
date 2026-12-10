defmodule Leastrio.Repo.Migrations.CreateDiscoveries do
  use Ecto.Migration

  def change do
    create table(:discoveries) do
      add(:path, :string, null: false)
      add(:color, :string, null: false)
      add(:discovered_at, :utc_datetime, null: false)
      add(:visits, :integer, null: false, default: 1)
    end

    create(unique_index(:discoveries, [:path]))
  end
end
