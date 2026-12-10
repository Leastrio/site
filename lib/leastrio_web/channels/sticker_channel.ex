defmodule LeastrioWeb.StickerChannel do
  use Phoenix.Channel

  @impl true
  def join("stickers:wall", _params, socket), do: {:ok, socket}
end
