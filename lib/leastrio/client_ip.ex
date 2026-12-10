defmodule LeastrioWeb.ClientIP do
  import Plug.Conn

  def get(conn) do
    case get_req_header(conn, "fly-client-ip") do
      [ip | _] -> ip
      [] -> conn.remote_ip |> :inet.ntoa() |> to_string()
    end
  end

  def from_connect_info(%{x_headers: headers, peer_data: peer}) do
    case List.keyfind(headers, "fly-client-ip", 0) do
      {_, ip} -> ip
      nil -> peer.address |> :inet.ntoa() |> to_string()
    end
  end
end
