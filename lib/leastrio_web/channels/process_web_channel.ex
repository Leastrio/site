defmodule LeastrioWeb.ProcessWebChannel do
  use Phoenix.Channel
  alias Leastrio.Internals.ProcessWeb

  @impl true
  def join("internals:web", _params, socket) do
    Process.set_label({:viewer, socket.assigns.public_id})
    {:ok, ProcessWeb.watch(self()), socket}
  end
end
