defmodule UniLED.API.Device do
  @enforce_keys [:name, :type, :id, :mac, :led]
  defstruct(@enforce_keys)

  alias UniLED.API.Raw, as: UAPI
  alias __MODULE__

  @get_path "/proxy/network/api/s/default/stat/device"
  @put_path "/proxy/network/api/s/default/rest/device"
  @led_states [:on, :off, :default]

  def get_all do
    @get_path
    |> UAPI.get()
    |> Enum.map(&new/1)
  end

  def get(mac) do
    @get_path
    |> Path.join(mac)
    |> UAPI.get()
    |> then(fn [d] -> new(d) end)
  end

  defp new(%{"name" => name, "type" => type, "_id" => id, "mac" => mac, "led_override" => led}) do
    %Device{
      name: name,
      type: type,
      id: id,
      mac: mac,
      led: String.to_existing_atom(led)
    }
  end

  def put_led(%Device{led: same} = device, same), do: device

  def put_led(%Device{id: id}, led) when led in @led_states do
    @put_path
    |> Path.join(id)
    |> UAPI.put(%{"led_override" => Atom.to_string(led)})
    |> then(fn [d] -> new(d) end)
  end
end
