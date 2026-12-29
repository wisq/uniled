defmodule UniLED.Toggle do
  use GenServer
  require Logger

  alias UniLED.API.Device, as: Device

  def child_spec(%Device{mac: mac} = device) do
    mac = String.replace(mac, ":", "")
    name = :"uniled_toggle_#{mac}"

    opts = [
      device: device,
      name: name
    ]

    %{
      id: name,
      start: {__MODULE__, :start_link, [opts]}
    }
  end

  def start_link(opts) do
    {%Device{} = device, opts} = Keyword.pop!(opts, :device)

    GenServer.start_link(__MODULE__, device, opts)
  end

  @impl true
  def init(%Device{name: name, led: led} = device) do
    PubSub.subscribe(self(), :wifi_clients)
    Logger.info("LED initially #{led} for AP: #{inspect(name)}")
    {:ok, device}
  end

  @impl true
  def handle_info(
        {:wifi_clients_by_mac, map},
        %Device{mac: mac, name: name, led: old_led} = device
      ) do
    count = Map.get(map, mac, 0)
    new_led = if count > 0, do: :on, else: :off

    if old_led != new_led do
      Logger.info("Turning #{new_led} LED for AP: #{inspect(name)} (#{count} clients)")
    else
      Logger.debug("Not adjusting LED for AP: #{inspect(name)} (#{count} clients)")
    end

    {:noreply, Device.put_led(device, new_led)}
  end
end
