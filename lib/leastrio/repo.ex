defmodule Leastrio.Repo do
  use Ecto.Repo,
    otp_app: :leastrio,
    adapter: Ecto.Adapters.SQLite3
end
