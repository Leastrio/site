defmodule LeastrioWeb.StickerController do
  use LeastrioWeb, :controller
  alias Leastrio.Sticker
  alias Leastrio.Repo
  import Ecto.Query

  plug LeastrioWeb.Plugs.RateLimit,
       [bucket: :stickers_min, limit: 5, per: 60_000] when action == :create

  plug LeastrioWeb.Plugs.RateLimit,
       [bucket: :stickers_day, limit: 50, per: 86_400_000] when action == :create

  def get(conn, _params) do
    stickers =
      from(s in Sticker,
        select: %{
          id: s.id,
          sticker: s.sticker,
          x: s.x,
          y: s.y,
          rot: s.rot,
          scale: s.scale
        }
      )
      |> Repo.all()

    json(conn, stickers)
  end

  def place(conn, params) do
    changeset = Sticker.changeset(%Sticker{}, params)

    case Repo.insert(changeset) do
      {:ok, saved} ->
        sticker = Map.take(saved, [:id, :sticker, :x, :y, :rot, :scale])
        LeastrioWeb.Endpoint.broadcast("stickers:wall", "new_sticker", sticker)
        json(conn, sticker)

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          errors: Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
        })
    end
  end
end
