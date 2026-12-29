# UniLED

Turns the LEDs on or off for UniFi wireless access points.

- If there's wifi clients connected, the LED turns on.
- If nobody's using it, the LED turns off.

## Installation

- `mix deps.get`
- Edit `config/config.exs` and replace the URL with your own server's URL.
- Get the TLS cert for your server and put it in `priv/server.pem`
  - Convenience script: `bin/get-cert <host>:<port>`
- `mix compile`
- On your UniFi server, generate an API key.
  - These are found under "Integrations" on the left sidebar.
- Put the resulting API key in your environment:
  - `export UNIFI_API_KEY=<your key>`

## Usage

- Development usage: `mix run --no-halt`
  - This will update your LEDs every second, and emit debug messages with current status.
- Production usage: `MIX_ENV=prod mix run --no-halt`
  - Reduces frequency to once every ten seconds, and skips the debug messages.

## Legal stuff

Copyright © 2026, Adrian Irving-Beer.

UniLED is released under the [MIT license](https://github.com/wisq/uniled/blob/main/LICENSE) and is provided with **no warranty**.  Use this code at your own risk, and be careful with your API key.

UniLED is not associated with or endorsed by Ubiquiti.  "UniFi" is a registered trademark of Ubiquiti, and is used in this library (without permission) only for the purposes of identifying Ubiquiti products and using their API.
