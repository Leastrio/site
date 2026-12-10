defmodule Leastrio.Internals.History do
  use GenServer

  @every_ms 1_000
  @keep 60

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def get, do: GenServer.call(__MODULE__, :get)

  @impl true
  def init(_) do
    schedule()
    {:ok, %{processes: [], memory: [], work: [], last: nil}}
  end

  @impl true
  def handle_info(:sample, state) do
    schedule()

    now = System.monotonic_time(:millisecond)
    {reductions, _} = :erlang.statistics(:reductions)

    work =
      case state.last do
        {then, before} when now > then -> [round((reductions - before) * 1000 / (now - then))]
        _ -> []
      end

    {:noreply,
     %{
       state
       | processes: keep(state.processes ++ [:erlang.system_info(:process_count)]),
         memory: keep(state.memory ++ [:erlang.memory(:total)]),
         work: keep(state.work ++ work),
         last: {now, reductions}
     }}
  end

  @impl true
  def handle_call(:get, _from, state) do
    {:reply, Map.take(state, [:processes, :memory, :work]), state}
  end

  defp keep(list), do: Enum.take(list, -@keep)
  defp schedule, do: Process.send_after(self(), :sample, @every_ms)
end
