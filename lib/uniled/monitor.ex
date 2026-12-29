defmodule UniLED.Monitor do
  use GenServer
  require Logger

  alias UniLED.API.Clients, as: ClientAPI

  @delay Application.compile_env!(:uniled, :frequency)

  def start_link(opts) do
    GenServer.start_link(__MODULE__, nil, opts)
  end

  @impl true
  def init(nil) do
    Process.send_after(self(), :refresh, @delay)
    {:ok, nil}
  end

  @impl true
  def handle_info(:refresh, state) do
    counts = ClientAPI.count_by_mac()
    Logger.debug(summary(counts))
    PubSub.publish(:wifi_clients, {:wifi_clients_by_mac, counts})

    Process.send_after(self(), :refresh, @delay)
    {:noreply, state}
  end

  defp summary(by_mac) do
    total = by_mac |> Map.values() |> Enum.sum()
    count = by_mac |> Enum.count()

    "Found #{total} clients across #{count} APs."
  end
end
