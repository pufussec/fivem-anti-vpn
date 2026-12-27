# fivem-anti-vpn

Stops VPNs, proxies and Tor when a player joins your FiveM or RedM server. It remembers answers, lets your staff through and never locks the server if the check is down.

> It uses the VPN detection of [Pufus](https://pufus.win), which we make, and needs an API key from a paid plan (API, Pro or Max). The resource itself is free and open.

## Install

1. Put this folder in your `resources`, with the name `anti-vpn`.
2. Copy `config.example.json` to `config.json` and paste your key.
3. Add this to `server.cfg`:

```
ensure anti-vpn
```

## Config

```json
{
  "key": "YOUR_API_KEY",
  "block": ["vpn", "tor", "datacenter"],
  "cache_hours": 6,
  "log": true,
  "checking": "Checking your connection...",
  "message": "Turn off your VPN or proxy and join again. If you don't use one, talk to us on Discord."
}
```

`block` chooses what is refused. Take out `datacenter` if people play through cloud gaming services, because those look like data centers. `log` writes each refusal to the server console, with the name and the kind but not the address.

## Let someone in

Give them the `antivpn.bypass` permission:

```
add_ace group.admin antivpn.bypass allow
add_ace identifier.license:abc123 antivpn.bypass allow
```

## How it behaves

- An address is checked once and remembered for `cache_hours`, until the resource restarts.
- Two people joining from the same address at the same time make one request.
- Local addresses aren't checked.
- **If the check fails or takes more than 8 seconds, the player gets in** and the console says why. An outage somewhere else shouldn't close your server.

## Know the limits

Detection is never perfect. A new VPN can pass, and a normal player can be caught by mistake, so refuse the connection and don't ban for it. The default message tells people where to ask.

Your key stays on the server: `config.json` isn't in the `files` of `fxmanifest.lua`, so players never download it. Git ignores it too.

The full answer of the API and its limits are in the [documentation](https://docs.pufus.win/#vpn-lookup).

## See also

[fivem-event-guard](https://github.com/pufussec/fivem-event-guard) checks what clients send in server events, with no service needed.

MIT license.
