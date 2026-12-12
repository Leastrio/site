defmodule LeastrioWeb.LinkController do
  use LeastrioWeb, :controller
  alias Leastrio.{Link, Repo}
  import Ecto.Query

  plug LeastrioWeb.Plugs.RateLimit,
       [bucket: :links_min, limit: 30, per: 60_000] when action != :go

  plug LeastrioWeb.Plugs.RequireToken when action != :go

  def go(conn, %{"name" => name}) do
    case Repo.get_by(Link, name: name) do
      nil ->
        conn |> put_status(404) |> text("no link called #{name}")

      link ->
        from(l in Link, where: l.id == ^link.id) |> Repo.update_all(inc: [clicks: 1])
        redirect(conn, external: link.url)
    end
  end

  def index(conn, _params) do
    links = Repo.all(from(l in Link, order_by: [desc: l.inserted_at, desc: l.id]))
    json(conn, %{links: Enum.map(links, &to_json/1)})
  end

  def create(conn, params) do
    name =
      case String.trim(params["name"] || "") do
        "" -> :crypto.strong_rand_bytes(3) |> Base.encode32(case: :lower, padding: false)
        name -> String.downcase(name)
      end

    case Repo.insert(
           Link.changeset(%Link{}, %{name: name, url: String.trim(params["url"] || "")})
         ) do
      {:ok, link} ->
        json(conn, to_json(link))

      {:error, changeset} ->
        {field, {message, _}} = hd(changeset.errors)
        conn |> put_status(422) |> json(%{error: "#{field}: #{message}"})
    end
  end

  def delete(conn, %{"name" => name}) when is_binary(name) do
    Repo.delete_all(from(l in Link, where: l.name == ^name))
    json(conn, %{deleted: name})
  end

  defp to_json(link), do: Map.take(link, [:name, :url, :clicks, :inserted_at])
end
