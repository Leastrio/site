defmodule LeastrioWeb.Presence do
  use Phoenix.Presence,
    otp_app: :leastrio,
    pubsub_server: Leastrio.PubSub
end
