defmodule Leastrio.Repo.Migrations.CreateStickers do
  use Ecto.Migration

  def change do
    create table(:stickers) do 
      add :sticker, :string, null: false
      add :x, :float, null: false
      add :y, :float, null: false
      add :rot, :float, null: false
      add :scale, :float, null: false

      timestamps(updated_at: false)
    end

    create index(:stickers, [:inserted_at])
  end
end
