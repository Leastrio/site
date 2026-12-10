defmodule LeastrioWeb.MusicChannel do
  use Phoenix.Channel

  @impl true
  def join("music:now", _params, socket) do
    {:ok, %{track: Leastrio.NowPlaying.current()}, socket}
  end
end
