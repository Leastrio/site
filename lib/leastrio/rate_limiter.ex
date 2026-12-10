defmodule Leastrio.RateLimiter do
  use GenServer

  @table __MODULE__

  def start_link(_), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def allow?(bucket, ip, limit, window_ms) do
    window = div(System.system_time(:millisecond), window_ms)
    expires = (window + 1) * window_ms
    key = {bucket, ip, window}
    :ets.update_counter(@table, key, {2, 1}, {key, 0, expires}) <= limit
  end

  @impl true
  def init(nil) do
    :ets.new(@table, [:named_table, :public, :set, write_concurrency: true])
    schedule_cleanup()
    {:ok, nil}
  end

  @impl true
  def handle_info(:cleanup, state) do
    now = System.system_time(:millisecond)
    :ets.select_delete(@table, [{{:_, :_, :"$1"}, [{:<, :"$1", now}], [true]}])
    schedule_cleanup()
    {:noreply, state}
  end

  defp schedule_cleanup, do: Process.send_after(self(), :cleanup, 60_000)
end
