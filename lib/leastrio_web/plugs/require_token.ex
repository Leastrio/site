defmodule LeastrioWeb.Plugs.RequireToken do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    expected = Application.fetch_env!(:leastrio, :r2)[:upload_token]
    given = conn |> get_req_header("authorization") |> List.first("")

    if is_binary(expected) and expected != "" and
         Plug.Crypto.secure_compare(given, "Bearer " <> expected) do
      conn
    else
      conn
      |> put_resp_content_type("application/json")
      |> send_resp(401, ~s({"error":"wrong password"}))
      |> halt()
    end
  end
end
