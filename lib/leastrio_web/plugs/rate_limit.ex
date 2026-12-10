defmodule LeastrioWeb.Plugs.RateLimit do
  import Plug.Conn
  alias Leastrio.RateLimiter

  def init(opts), do: Map.new(opts)

  def call(conn, %{bucket: bucket, limit: limit, per: per}) do
    if RateLimiter.allow?(bucket, LeastrioWeb.ClientIP.get(conn), limit, per) do
      conn
    else
      conn
      |> put_resp_header("retry-after", Integer.to_string(div(per, 1000)))
      |> put_resp_content_type("application/json")
      |> send_resp(429, ~s({"error":"slow down a little"}))
      |> halt()
    end
  end
end
