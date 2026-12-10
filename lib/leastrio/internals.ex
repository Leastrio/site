defmodule Leastrio.Internals do
  alias Leastrio.{Repo, Counter, Sticker}

  def vm do
    memory = :erlang.memory()
    {uptime_ms, _} = :erlang.statistics(:wall_clock)
    {reductions_total, _} = :erlang.statistics(:reductions)

    %{
      uptime_ms: uptime_ms,
      processes: :erlang.system_info(:process_count),
      process_limit: :erlang.system_info(:process_limit),
      ports: :erlang.system_info(:port_count),
      atoms: :erlang.system_info(:atom_count),
      run_queue: :erlang.statistics(:run_queue),
      schedulers: :erlang.system_info(:schedulers_online),
      reductions_total: reductions_total,
      memory: %{
        total: memory[:total],
        processes: memory[:processes],
        binary: memory[:binary],
        code: memory[:code],
        ets: memory[:ets],
        atom: memory[:atom]
      }
    }
  end

  def site do
    %{
      online: "visitors:lobby" |> LeastrioWeb.Presence.list() |> map_size(),
      visitors: Counter.get("visitors"),
      stickers: Repo.aggregate(Sticker, :count)
    }
  end

  def about do
    %{
      elixir: System.version(),
      otp: List.to_string(:erlang.system_info(:otp_release)),
      phoenix: to_string(Application.spec(:phoenix, :vsn)),
      region: System.get_env("FLY_REGION") || "localhost"
    }
  end

  def top_processes(count \\ 6) do
    Process.list()
    |> Enum.flat_map(fn pid ->
      case Process.info(pid, [:memory, :registered_name, :message_queue_len]) do
        nil -> []
        info -> [{pid, info}]
      end
    end)
    |> Enum.sort_by(fn {_pid, info} -> -info[:memory] end)
    |> Enum.take(count)
    |> Enum.map(fn {pid, info} ->
      %{
        name: name(pid, info[:registered_name]),
        memory: info[:memory],
        queue: info[:message_queue_len]
      }
    end)
  end

  defp name(_pid, name) when is_atom(name), do: inspect(name)

  defp name(pid, _not_registered) do
    {mod, fun, arity} = :proc_lib.translate_initial_call(pid)
    "#{inspect(mod)}.#{fun}/#{arity}"
  end
end
