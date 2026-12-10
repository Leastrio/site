defmodule LeastrioWeb.InternalsChannel do
  use Phoenix.Channel
  alias Leastrio.Internals

  @tick_ms 1_000
  @site_every 5

  @impl true
  def join("internals:live", _params, socket) do
    send(self(), :tick)

    {:ok, Map.put(Internals.about(), :history, Internals.History.get()),
     assign(socket, tick: 0, last: nil, site: nil)}
  end

  @impl true
  def handle_info(:tick, socket) do
    Process.send_after(self(), :tick, @tick_ms)

    now = System.monotonic_time(:millisecond)
    vm = Internals.vm()

    per_sec =
      case socket.assigns.last do
        {then, before} when now > then ->
          round((vm.reductions_total - before) * 1000 / (now - then))

        _ ->
          0
      end

    site =
      if is_nil(socket.assigns.site) or rem(socket.assigns.tick, @site_every) == 0,
        do: Internals.site(),
        else: socket.assigns.site

    push(socket, "stats", %{
      vm: vm |> Map.delete(:reductions_total) |> Map.put(:reductions_per_sec, per_sec),
      site: site,
      top: Internals.top_processes()
    })

    {:noreply,
     assign(socket, tick: socket.assigns.tick + 1, last: {now, vm.reductions_total}, site: site)}
  end
end
