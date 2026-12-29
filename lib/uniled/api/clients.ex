defmodule UniLED.API.Clients do
  alias UniLED.API.Raw, as: UAPI

  def count_by_mac do
    UAPI.get("/proxy/network/api/s/default/stat/sta")
    |> Enum.reduce(%{}, fn
      %{"is_wired" => true}, acc -> acc
      %{"ap_mac" => mac}, acc -> Map.update(acc, mac, 1, fn c -> c + 1 end)
    end)
  end
end
