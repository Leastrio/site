defmodule Leastrio.Internals.ProcessWeb do
  use GenServer

  @topic "internals:web"
  @every 2_000
  @max_visitors 40
  @fields [:registered_name, :memory, :reductions, :message_queue_len, :links, :monitors]

  def start_link(_), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def watch(pid), do: GenServer.call(__MODULE__, {:watch, pid})

  @impl true
  def init(nil), do: {:ok, %{watchers: MapSet.new(), prev: %{}, at: now(), last: nil, timer: nil}}

  @impl true
  def handle_call({:watch, pid}, _from, state) do
    Process.monitor(pid)
    state = %{state | watchers: MapSet.put(state.watchers, pid)}
    state = if state.last && now() - state.at < 1_000, do: state, else: take(state)
    {:reply, state.last, keep_ticking(state)}
  end

  @impl true
  def handle_info(:tick, state) do
    if MapSet.size(state.watchers) == 0 do
      {:noreply, %{state | timer: nil, prev: %{}}}
    else
      state = take(state)
      LeastrioWeb.Endpoint.broadcast(@topic, "snapshot", state.last)
      {:noreply, %{state | timer: Process.send_after(self(), :tick, @every)}}
    end
  end

  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    {:noreply, %{state | watchers: MapSet.delete(state.watchers, pid)}}
  end

  defp keep_ticking(%{timer: nil} = state),
    do: %{state | timer: Process.send_after(self(), :tick, @every)}

  defp keep_ticking(state), do: state

  defp take(state) do
    now = now()
    secs = max(now - state.at, 1) / 1000
    procs = app_processes()
    prev = Map.new(procs, fn {pid, info} -> {pid, info.reductions} end)
    %{state | last: build(procs, state.prev, secs), prev: prev, at: now}
  end

  defp now, do: System.monotonic_time(:millisecond)

  defp app_processes do
    master = :application_controller.get_master(:leastrio)

    for pid <- Process.list(),
        Process.info(pid, :group_leader) == {:group_leader, master},
        info <- [Process.info(pid, @fields)],
        info != nil,
        do: {pid, Map.new(info)}
  end

  defp build(procs, prev, secs) do
    alive = MapSet.new(procs, &elem(&1, 0))

    nodes =
      for {pid, info} <- procs do
        {kind, label, who, named} = describe(pid, info)
        work = info.reductions - Map.get(prev, pid, info.reductions)

        %{
          id: id(pid),
          label: label,
          kind: kind,
          who: who,
          named: named,
          memory: info.memory,
          work: round(work / secs),
          queue: info.message_queue_len,
          count: 1
        }
      end

    links =
      for {pid, info} <- procs,
          other <- info.links,
          is_pid(other),
          pid < other,
          MapSet.member?(alive, other),
          do: %{a: id(pid), b: id(other), type: "link"}

    monitors =
      for {pid, info} <- procs,
          {:process, other} <- info.monitors,
          is_pid(other),
          MapSet.member?(alive, other),
          do: %{a: id(pid), b: id(other), type: "monitor"}

    nodes = adopt_sockets(nodes, monitors)
    {nodes, edges} = collapse(nodes, Enum.uniq(links ++ monitors))
    {nodes, edges, hidden} = cap_visitors(nodes, edges)
    %{nodes: nodes, edges: edges, hidden: hidden}
  end

  defp adopt_sockets(nodes, monitors) do
    kinds = Map.new(nodes, &{&1.id, &1.kind})
    owner = for n <- nodes, n.who != nil, into: %{}, do: {n.id, n.who}

    owners =
      for %{a: a, b: b} <- monitors,
          {conn, other} <- [{a, b}, {b, a}],
          kinds[conn] == "conn",
          who <- [owner[other]],
          who != nil,
          into: %{},
          do: {conn, who}

    for n <- nodes do
      case Map.fetch(owners, n.id) do
        {:ok, who} -> %{n | kind: "socket", label: "websocket", who: who}
        :error -> n
      end
    end
  end

  defp describe(pid, info) do
    {supervisor?, module} =
      case :proc_lib.translate_initial_call(pid) do
        {:supervisor, mod, _} -> {true, mod}
        {:proc_lib, :init_p, 5} -> {false, spawned_from(pid)}
        {mod, _, _} -> {false, mod}
        _ -> {false, :unknown}
      end

    name = if info.registered_name == [], do: nil, else: info.registered_name
    module_text = inspect(module)

    case :proc_lib.get_label(pid) do
      {:visitor, who} ->
        {"visitor", "VisitorsChannel", who, false}

      {:viewer, who} ->
        {"viewer", "ProcessWebChannel", who, false}

      {:socket, who} ->
        {"socket", "websocket", who, false}

      _ ->
        kind =
          cond do
            supervisor? -> "sup"
            String.starts_with?(module_text, ["DBConnection", "Ecto", "Exqlite"]) -> "db"
            String.starts_with?(module_text, ["ThousandIsland", "Bandit"]) -> "conn"
            String.starts_with?(module_text, ["Phoenix", "LeastrioWeb"]) -> "phx"
            true -> "worker"
          end

        {kind, if(name, do: inspect(name), else: module_text), nil, name != nil}
    end
  end

  defp spawned_from(pid) do
    case Process.info(pid, [:initial_call, :current_function]) do
      [initial_call: {m, _, _}, current_function: {current, _, _}]
      when m in [:erlang, :proc_lib] ->
        current

      [initial_call: {mod, _, _}, current_function: _] ->
        mod

      _ ->
        :unknown
    end
  end

  defp collapse(nodes, edges) do
    {nodes, edges} = merge_identical(nodes, edges)
    merge_identical(nodes, edges)
  end

  defp merge_identical(nodes, edges) do
    by_id = Map.new(nodes, &{&1.id, &1})
    base = fn label -> String.replace(label, ~r/\d+$/, "") end

    neighbors =
      Enum.reduce(edges, %{}, fn e, acc ->
        acc
        |> Map.update(e.a, [e.b], &[e.b | &1])
        |> Map.update(e.b, [e.a], &[e.a | &1])
      end)

    personal? = fn n ->
      n.kind in ["visitor", "viewer", "socket"] or
        Enum.any?(
          Map.get(neighbors, n.id, []),
          &(by_id[&1].kind in ["visitor", "viewer", "socket"])
        )
    end

    groups =
      nodes
      |> Enum.reject(personal?)
      |> Enum.group_by(fn n ->
        shape = neighbors |> Map.get(n.id, []) |> Enum.map(&base.(by_id[&1].label)) |> Enum.sort()
        {base.(n.label), n.kind, shape}
      end)
      |> Map.values()
      |> Enum.filter(&(length(&1) > 2))

    rep = for [keep | _] = group <- groups, n <- group, into: %{}, do: {n.id, keep.id}

    merged =
      Map.new(groups, fn [keep | _] = group ->
        {keep.id,
         %{
           keep
           | label: base.(keep.label),
             count: total(group, :count),
             memory: total(group, :memory),
             work: total(group, :work),
             queue: total(group, :queue)
         }}
      end)

    nodes = for n <- nodes, Map.get(rep, n.id, n.id) == n.id, do: Map.get(merged, n.id, n)

    edges =
      edges
      |> Enum.map(&%{&1 | a: Map.get(rep, &1.a, &1.a), b: Map.get(rep, &1.b, &1.b)})
      |> Enum.reject(&(&1.a == &1.b))
      |> Enum.map(fn
        %{type: "link", a: a, b: b} = e when a > b -> %{e | a: b, b: a}
        e -> e
      end)
      |> Enum.uniq()

    {nodes, edges}
  end

  defp total(group, key), do: group |> Enum.map(&Map.fetch!(&1, key)) |> Enum.sum()

  defp cap_visitors(nodes, edges) do
    extra =
      nodes
      |> Enum.filter(&(&1.kind == "visitor"))
      |> Enum.drop(@max_visitors)
      |> MapSet.new(& &1.id)

    if MapSet.size(extra) == 0 do
      {nodes, edges, 0}
    else
      {Enum.reject(nodes, &MapSet.member?(extra, &1.id)),
       Enum.reject(edges, &(MapSet.member?(extra, &1.a) or MapSet.member?(extra, &1.b))),
       MapSet.size(extra)}
    end
  end

  defp id(pid), do: pid |> :erlang.pid_to_list() |> List.to_string()
end
