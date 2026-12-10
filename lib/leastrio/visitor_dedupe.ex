defmodule Leastrio.VisitorDedupe do
  use GenServer

  @table :visitor_dedupe
  @ttl_seconds 24 * 60 * 60
  @sweep_every :timer.hours(1)

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def hash(ip) when is_binary(ip) do
    salt = LeastrioWeb.Endpoint.config(:secret_key_base)
    :crypto.hash(:sha256, [salt, ip]) |> Base.encode16(case: :lower)
  end

  def first_visit_today?(hash) do
    now = System.system_time(:second)

    case :ets.lookup(@table, hash) do
      [{_, seen}] when now - seen < @ttl_seconds ->
        false

      [_expired] ->
        :ets.insert(@table, {hash, now})
        true

      [] ->
        :ets.insert_new(@table, {hash, now})
    end
  end

  @impl true
  def init(_) do
    :ets.new(@table, [
      :named_table,
      :public,
      :set,
      read_concurrency: true,
      write_concurrency: true
    ])

    schedule_sweep()
    {:ok, nil}
  end

  @impl true
  def handle_info(:sweep, state) do
    cutoff = System.system_time(:second) - @ttl_seconds
    :ets.select_delete(@table, [{{:_, :"$1"}, [{:<, :"$1", cutoff}], [true]}])
    schedule_sweep()
    {:noreply, state}
  end

  defp schedule_sweep, do: Process.send_after(self(), :sweep, @sweep_every)
end
