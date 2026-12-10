defmodule LeastrioWeb.UserSocket do
  use Phoenix.Socket

  channel "visitors:lobby", LeastrioWeb.VisitorsChannel
  channel "stickers:wall", LeastrioWeb.StickerChannel
  channel "internals:live", LeastrioWeb.InternalsChannel
  channel "internals:web", LeastrioWeb.ProcessWebChannel
  channel "music:now", LeastrioWeb.MusicChannel

  @impl true
  def connect(%{"visitor_id" => id}, socket, connect_info)
      when is_binary(id) and byte_size(id) in 8..64 do
    if Leastrio.RateLimiter.allow?(
         :sockets,
         LeastrioWeb.ClientIP.from_connect_info(connect_info),
         20,
         60_000
       ) do
      salt = LeastrioWeb.Endpoint.config(:secret_key_base)

      public_id =
        :crypto.hash(:sha256, [salt, id])
        |> Base.url_encode64(padding: false)
        |> binary_part(0, 16)

      {:ok, assign(socket, visitor_id: id, public_id: public_id)}
    else
      :error
    end
  end

  def connect(_params, _socket, _connect_info), do: :error

  @impl true
  def id(_socket), do: nil
end
