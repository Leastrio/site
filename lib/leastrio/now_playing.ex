defmodule Leastrio.NowPlaying do
  use GenServer
  require Logger

  @topic "music:now"
  @every 20_000
  @api "https://api.spotify.com/v1/me/player"
  @token_url "https://accounts.spotify.com/api/token"

  def start_link(_), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  def current, do: GenServer.call(__MODULE__, :current)

  @impl true
  def init(nil) do
    config = Application.get_env(:leastrio, __MODULE__, [])
    state = %{config: nil, token: nil, expires_at: 0, track: nil, last_seen: nil}

    if Enum.all?([:client_id, :client_secret, :refresh_token], &config[&1]) do
      send(self(), :poll)
      {:ok, %{state | config: config}}
    else
      Logger.info("now playing: spotify credentials not set, not polling")
      {:ok, state}
    end
  end

  @impl true
  def handle_call(:current, _from, state), do: {:reply, state.track, state}

  @impl true
  def handle_info(:poll, state) do
    Process.send_after(self(), :poll, @every)

    case ensure_token(state) do
      {:ok, state} ->
        {:noreply, poll(state)}

      {:error, reason} ->
        Logger.warning("now playing: token refresh failed: #{inspect(reason)}")
        {:noreply, state}
    end
  end

  defp poll(state) do
    case fetch(state) do
      {:ok, track, state} when track != state.track ->
        LeastrioWeb.Endpoint.broadcast(@topic, "track", %{track: track})
        %{state | track: track}

      {:ok, _same, state} ->
        state

      {:error, :unauthorized} ->
        %{state | token: nil}

      {:error, reason} ->
        Logger.warning("now playing: #{inspect(reason)}")
        state
    end
  end

  defp ensure_token(%{token: token, expires_at: expires_at} = state) when is_binary(token) do
    if System.monotonic_time(:second) < expires_at, do: {:ok, state}, else: refresh(state)
  end

  defp ensure_token(state), do: refresh(state)

  defp refresh(%{config: config} = state) do
    case Req.post(@token_url,
           form: [grant_type: "refresh_token", refresh_token: config[:refresh_token]],
           auth: {:basic, "#{config[:client_id]}:#{config[:client_secret]}"},
           retry: false
         ) do
      {:ok, %{status: 200, body: %{"access_token" => token, "expires_in" => seconds}}} ->
        {:ok, %{state | token: token, expires_at: System.monotonic_time(:second) + seconds - 60}}

      {:ok, %{status: status, body: body}} ->
        {:error, {status, body}}

      {:error, error} ->
        {:error, error}
    end
  end

  defp fetch(state) do
    case get("/currently-playing", state.token) do
      {:ok, 200, %{"item" => %{"type" => "track"} = item} = body} ->
        playing = body["is_playing"] == true
        track = to_track(item, playing, nil)

        last_seen =
          if playing or is_nil(state.last_seen) or not same_song?(state.track, track),
            do: now(),
            else: state.last_seen

        {:ok, track, %{state | last_seen: last_seen}}

      {:ok, status, _} when status in [200, 204] ->
        idle(state)

      {:ok, 401, _} ->
        {:error, :unauthorized}

      {:ok, status, body} ->
        {:error, {status, body}}

      {:error, error} ->
        {:error, error}
    end
  end

  defp idle(state) do
    remembered =
      state.track &&
        %{state.track | now_playing: false, played_at: state.track.played_at || state.last_seen}

    case recent(state.token) do
      {:ok, %{played_at: at} = latest}
      when is_integer(at) and (is_nil(remembered) or at > remembered.played_at) ->
        {:ok, latest, state}

      {:ok, _older_or_nil} ->
        {:ok, remembered, state}

      {:error, :unauthorized} ->
        {:error, :unauthorized}

      {:error, _reason} when not is_nil(remembered) ->
        {:ok, remembered, state}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp recent(token) do
    case get("/recently-played?limit=1", token) do
      {:ok, 200, %{"items" => [%{"track" => item, "played_at" => at} | _]}} ->
        {:ok, to_track(item, false, to_unix(at))}

      {:ok, 200, _} ->
        {:ok, nil}

      {:ok, 401, _} ->
        {:error, :unauthorized}

      {:ok, status, body} ->
        {:error, {status, body}}

      {:error, error} ->
        {:error, error}
    end
  end

  defp get(path, token) do
    case Req.get(@api <> path, auth: {:bearer, token}, retry: false, receive_timeout: 10_000) do
      {:ok, %{status: status, body: body}} -> {:ok, status, body}
      {:error, error} -> {:error, error}
    end
  end

  defp same_song?(nil, _), do: false
  defp same_song?(a, b), do: a.url == b.url and a.title == b.title

  defp now, do: System.system_time(:second)

  defp to_track(item, playing, played_at) do
    images = get_in(item, ["album", "images"]) || []
    cover = Enum.at(images, 1) || List.first(images)

    %{
      title: item["name"],
      artist: item["artists"] |> List.wrap() |> Enum.map_join(", ", & &1["name"]),
      album: get_in(item, ["album", "name"]),
      cover: cover && cover["url"],
      url: get_in(item, ["external_urls", "spotify"]),
      now_playing: playing,
      played_at: played_at
    }
  end

  defp to_unix(iso) do
    case DateTime.from_iso8601(iso) do
      {:ok, datetime, _} -> DateTime.to_unix(datetime)
      _ -> nil
    end
  end
end
