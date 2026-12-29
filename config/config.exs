import Config

config :uniled,
  # URL to reach the local Unifi console:
  api_url: "https://unifi.wisq.org:11443",
  # Milliseconds between refreshing the client counts:
  frequency: 10_000

import_config "#{config_env()}.exs"
