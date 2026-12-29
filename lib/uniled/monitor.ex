defmodule UniLED.Monitor do
  use GenServer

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
    PubSub.publish(
      :wifi_clients,
      {:wifi_clients_by_mac, ClientAPI.count_by_mac()}
    )

    Process.send_after(self(), :refresh, @delay)
    {:noreply, state}
  end
end
