defmodule LeastrioWeb.VisitController do
  use LeastrioWeb, :controller
  alias Leastrio.{Counter, VisitorDedupe}

  @counter "visitors"

  plug LeastrioWeb.Plugs.RateLimit,
       [bucket: :visits, limit: 30, per: 60_000] when action == :create

  def create(conn, _params) do
    hash = conn |> LeastrioWeb.ClientIP.get() |> VisitorDedupe.hash()

    total =
      if VisitorDedupe.first_visit_today?(hash) do
        total = Counter.increment(@counter)
        LeastrioWeb.Endpoint.broadcast("visitors:lobby", "total", %{total: total})
        total
      else
        Counter.get(@counter)
      end

    json(conn, %{total: total})
  end
end
