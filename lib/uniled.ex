defmodule UniLED do
  use Application

  alias UniLED.API.Device

  def start(_type, _args) do
    children =
      [
        PubSub,
        UniLED.Monitor
      ] ++ device_children()

    opts = [strategy: :one_for_one, name: UniLED.Supervisor]
    Supervisor.start_link(children, opts)
  end

  def device_children do
    Device.get_all()
    |> Enum.filter(&(&1.type == "uap"))
    |> Enum.map(&UniLED.Toggle.child_spec/1)
  end
end
