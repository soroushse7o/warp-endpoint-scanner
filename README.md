# WARP Endpoint Scanner + Wire-g Installer

An interactive shell tool for finding healthy Cloudflare WARP endpoints, generating free WireGuard configs, installing `wire-g`, and cloning WARP licenses.

The interface is **bilingual**. At startup the script asks you to choose English or Persian; you can also set `WARP_LANG=en` or `WARP_LANG=fa` to skip the prompt. Every menu entry, prompt, status message, and error is translated — technical tokens such as `wgcf`, `wire-g`, `V2rayNG`, and `Endpoint` are kept in their original form.

## Features

- IPv4 and IPv6 endpoint scanning in small batches, stopping as soon as the requested number of healthy endpoints is found.
- Free WARP config generation with `wgcf`, with the scanned endpoint injected automatically.
- Output ready for `V2rayNG`, `NekoBox`, and the official WireGuard client.
- `wire-g` installer (run `wire-g` for a config, `wire-g -h` for help).
- WARP license cloner with randomly selected built-in licenses or one you provide; results are written to `output.txt`.
- Full English / Persian UI. Set `WARP_LANG=fa` for a fully Persian run.

## Quick start

### Linux and Android / Termux

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh)
```

### iPhone / iSH

```bash
curl -sSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh -o install.sh && chmod +x install.sh && bash install.sh
```

### Start directly in Persian

```bash
WARP_LANG=fa bash <(curl -fsSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh)
```

## Menu

| Option | What it does |
|--------|--------------|
| `1` | Scan IPv4 endpoints; asks for the number of healthy endpoints and how many IPs to test (maximum 3584 unique IPv4 addresses in the built-in ranges). |
| `2` | Scan IPv6 endpoints with the same two parameters. |
| `3` | Generate a free WARP config with `wgcf` and add the best scanned endpoint. |
| `4` | Install `wire-g`. Then run `wire-g` for a config or `wire-g -h` for the full help. |
| `5` | Clone WARP licenses; output is saved to `output.txt`. Press Enter to use a built-in random license. |
| `0` | Exit. |

## Notes

- If a generated config fails to import, paste it into a plain text editor first and remove extra spaces before copying it into `V2rayNG` or `NekoBox`.
- For IPv6 in `V2rayNG`, wrap the address in `[ ]`, for example `[2606:4700:d0::1836:b925:ebb2:5eb1]`. IPv6 may not work on some mobile carriers and can return a timeout.
- Replace `engage.cloudflareclient.com` in a generated config with a scanned endpoint, because that hostname is filtered on some networks.
- Do not request too many free configs in a short time: the upstream API returns `Too Many Requests` and you must wait.
- To upgrade a license to WARP Plus after getting a config, run `WGCF_LICENSE_KEY="Your License" wgcf update`.
- Scan results are written to `result.csv` with the columns `IP:PORT, LOSS, DELAY`. This CSV header stays in English because it is a data format.

## Project structure

```
README.md              this file (English)
README.fa.md           Persian documentation
endip/install.sh       bilingual interactive installer / scanner
endip/wire-g.sh        wire-g helper (encrypted shell bundle)
endip/result.csv       sample scan results
endip/386              warpendpoint binary, 32-bit x86
endip/amd64            warpendpoint binary, 64-bit x86
endip/arm              warpendpoint binary, ARMv7
endip/arm64            warpendpoint binary, ARM64
endip/wgcf             wgcf binary for Android / Termux
endip/win_warp_ip.zip  Windows endpoint scanner
```

## Credits

Original author: [Peyman (Ptechgithub)](https://github.com/Ptechgithub)

Updated by: [soroushse7o](https://github.com/soroushse7o)

Thanks to [P3TERX](https://github.com/P3TERX/warp.sh), [yonggekkk](https://github.com/yonggekkk), [Misaka-blog](https://github.com/Misaka-blog), [ViRb3](https://github.com/ViRb3/wgcf), and [ProjectWARP](https://gitlab.com/ProjectWARP).

Telegram channel: [WireVpnGuard](https://t.me/WireVpnGuard)
