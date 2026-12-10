defmodule Leastrio.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      Leastrio.Repo,
      {Ecto.Migrator, repos: Application.fetch_env!(:leastrio, :ecto_repos)},
      {Phoenix.PubSub, name: Leastrio.PubSub},
      Leastrio.Internals.ProcessWeb,
      LeastrioWeb.Presence,
      Leastrio.VisitorDedupe,
      Leastrio.Internals.History,
      Leastrio.Blog,
      Leastrio.RateLimiter,
      LeastrioWeb.Endpoint,
      Leastrio.NowPlaying
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Leastrio.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    LeastrioWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
