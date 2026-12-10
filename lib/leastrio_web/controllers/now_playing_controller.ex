defmodule LeastrioWeb.NowPlayingController do
  use LeastrioWeb, :controller

  def show(conn, _params) do
    json(conn, %{track: Leastrio.NowPlaying.current()})
  end
end
