defmodule LeastrioWeb.VisitorsChannel do
  use Phoenix.Channel
  alias LeastrioWeb.Presence

  @private_paths ["/help", "/seraiah"]

  @impl true
  def join("visitors:lobby", params, socket) do
    Process.set_label({:visitor, socket.assigns.public_id})
    send(self(), :after_join)
    {:ok, %{me: socket.assigns.public_id}, assign(socket, :path, clean_path(params["path"]))}
  end

  @impl true
  def handle_info(:after_join, socket) do
    {:ok, _} = Presence.track(socket, socket.assigns.public_id, %{path: socket.assigns.path})
    push(socket, "presence_state", Presence.list(socket))
    {:noreply, socket}
  end

  @impl true
  def handle_in("navigate", %{"path" => path}, socket) do
    path = clean_path(path)
    {:ok, _} = Presence.update(socket, socket.assigns.public_id, %{path: path})
    {:noreply, assign(socket, :path, path)}
  end

  defp clean_path(path) when is_binary(path) and byte_size(path) <= 200 do
    if path in @private_paths, do: nil, else: path
  end

  defp clean_path(_), do: nil
end
