# ha-ir-learner — copy any IR remote into Home Assistant

[![Lint](https://github.com/jwklijnsma/ha-ir-learner/actions/workflows/lint.yml/badge.svg)](https://github.com/jwklijnsma/ha-ir-learner/actions/workflows/lint.yml)
[![Docs](https://github.com/jwklijnsma/ha-ir-learner/actions/workflows/docs.yml/badge.svg)](https://jwklijnsma.github.io/ha-ir-learner/)
[![Release](https://img.shields.io/github/v/release/jwklijnsma/ha-ir-learner?sort=semver)](https://github.com/jwklijnsma/ha-ir-learner/releases)

**Press a key on your remote, get a button in Home Assistant.**

A Home Assistant package for Tuya-style **Zigbee IR blasters** (ZS06, UFO-R11,
TS1201, HOBEIAN, …) on **Zigbee2MQTT**. Turn on *IR learn mode*, press the keys of
your TV, LED strip or air-con remote one by one, and every key becomes a real
`button` entity under a device *IR &lt;remote name&gt;* — for dashboards,
automations and voice assistants.

📖 **Documentation: <https://jwklijnsma.github.io/ha-ir-learner/>**

<p align="center">
  <img src="docs/assets/screenshots/ir-learner-dashboard.png" alt="IR Learner dashboard" width="760">
</p>

```
remote ──IR──► Zigbee IR blaster ──► Zigbee2MQTT ──learned_ir_code──► ir_learner package
                                                                           │ MQTT discovery (retained)
                       button.ir_<remote>_<key> ◄──────────────────────────┘
                              │ press: {"ir_code_to_send": …}
                              └──► Zigbee2MQTT ──► blaster ──IR──► your device
```

## Features

- **Learn by pressing** — no copying codes out of the Zigbee2MQTT front-end, no YAML per key.
- **Real button entities** via MQTT discovery, retained on the broker: they survive restarts.
- **Full-length codes** — read from the raw MQTT message, not the 255-character-limited sensor.
- **Key order** — list the keys once and the learner tells you which one to press next.
- **Blasters with a learn button** (e.g. HOBEIAN) work as well as the classic `learn_ir_code` switch.
- **Installer** for Container (Docker/Podman), Core and Proxmox LXCs — checks the config, rolls back on errors.
- **Dashboards**: a learning dashboard, and a 24-key RGB LED strip remote card.

## Install

**Home Assistant OS:** copy [`packages/ir_learner.yaml`](packages/ir_learner.yaml) to
`/config/packages/` (File editor add-on), make sure `configuration.yaml` has

```yaml
homeassistant:
  packages: !include_dir_named packages
```

and restart.

**Container / Core / LXC:**

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/install.sh)"
```

**Proxmox host** (Home Assistant in an LXC):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/proxmox-install.sh)"
```

## Use

1. **Settings → Devices & services → Helpers**, search `IR`: set **IR blaster** to
   your blaster's Zigbee2MQTT friendly name.
2. Fill in **Remote name** (`tv`) and, per key, **Next key name** (`power`) —
   or once a **Key order** (`power,mute,vol_up,vol_down`).
3. Turn **IR learn mode** on, hold the remote close to the blaster and press each key once.
4. Use `button.ir_tv_power` anywhere.

<p align="center">
  <img src="docs/assets/screenshots/led-strip-remote.png" alt="24-key LED strip remote card" width="420">
</p>

Details, supported blasters and troubleshooting: **[the docs](https://jwklijnsma.github.io/ha-ir-learner/)**.

## Requirements

Home Assistant 2025.10+, the MQTT integration (discovery on), Zigbee2MQTT, and an IR
blaster that exposes `learn_ir_code`, `learned_ir_code` and `ir_code_to_send`.
ZHA is not supported.

## License

[MIT](LICENSE)
