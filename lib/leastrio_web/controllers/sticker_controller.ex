defmodule LeastrioWeb.StickerController do
  use LeastrioWeb, :controller
  alias Leastrio.Sticker
  alias Leastrio.Repo
  import Ecto.Query

  def get(conn, _params) do
    stickers = 
      from(s in Sticker, select: %{
        sticker: s.sticker,
        x: s.x,
        y: s.y,
        rot: s.rot,
        scale: s.scale
      })
      |> Repo.all()

    json(conn, stickers)
  end

  def place(conn, params) do
    changeset = Sticker.changeset(%Sticker{}, params)
    case Repo.insert(changeset) do
      {:ok, _sticker} -> json(conn, :ok)
      {:error, changeset} -> 
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          errors: Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
        })
    end
  end
end
