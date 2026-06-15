defmodule LeastrioWeb.RingController do
  use LeastrioWeb, :controller
  alias Leastrio.WebRing

  def home(conn, _params) do
    index_path = Path.join(:code.priv_dir(:leastrio), "static/ring.html")

    conn
    |> put_resp_header("content-type", "text/html")
    |> send_file(200, index_path)
  end

  def previous(conn, %{"domain" => domain}) do
    prev_domain = WebRing.previous(domain) |> WebRing.to_url()
    redirect(conn, external: prev_domain)
  end

  def next(conn, %{"domain" => domain}) do
    next_domain = WebRing.next(domain) |> WebRing.to_url()
    redirect(conn, external: next_domain)
  end

  def random(conn, %{"domain" => domain}) do
    rand_domain = WebRing.random(domain) |> WebRing.to_url()
    redirect(conn, external: rand_domain)
  end

  def domains(conn, _params) do
    json(conn, WebRing.domains())
  end
end
