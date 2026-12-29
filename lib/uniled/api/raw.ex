defmodule UniLED.API.Raw do
  @base_url Application.compile_env!(:uniled, :api_url)
  @tls_certs :code.priv_dir(:uniled)
             |> Path.join("server.pem")
             |> File.read!()
             |> :public_key.pem_decode()
             |> Enum.map(fn {:Certificate, der, :not_encrypted} -> der end)

  defp api_key, do: Application.get_env(:uniled, :api_key, "")

  defp verify_cert(cert, {:bad_cert, :selfsigned_peer}, state) do
    der = :public_key.pkix_encode(:OTPCertificate, cert, :otp)

    if der in @tls_certs do
      {:valid, state}
    else
      {:fail, {:bad_cert, :selfsigned_peer}}
    end
  end

  defp verify_cert(_cert, {:bad_cert, _} = reason, _state), do: {:fail, reason}
  defp verify_cert(_cert, {:extension, _}, state), do: {:unknown, state}
  defp verify_cert(_cert, :valid, state), do: {:valid, state}
  defp verify_cert(_cert, :valid_peer, state), do: {:valid, state}

  defp req_new do
    Req.new(
      base_url: @base_url,
      headers: %{
        "x-api-key" => api_key(),
        "accept" => "application/json"
      },
      connect_options: [
        transport_opts: [
          verify: :verify_peer,
          verify_fun: {&verify_cert/3, []},
          cacerts: @tls_certs
        ]
      ]
    )
  end

  def get(url) do
    req_new()
    |> Req.get!(url: url)
    |> then(fn %Req.Response{status: s, body: %{"data" => d}} when s == 200 -> d end)
  end

  def put(url, body) do
    req_new()
    |> Req.put!(
      url: url,
      body: Jason.encode!(body),
      headers: %{"content_type" => "application/json"}
    )
    |> then(fn %Req.Response{status: s, body: %{"data" => d}} when s == 200 -> d end)
  end
end
