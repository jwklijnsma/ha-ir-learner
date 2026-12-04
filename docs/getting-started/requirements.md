# Requirements

| What | Notes |
|---|---|
| **Home Assistant** | 2024.10 or newer (the package uses the `triggers:` / `actions:` syntax). Any install type. |
| **MQTT integration** | Connected to the same broker as Zigbee2MQTT, with discovery on (the default prefix `homeassistant`). |
| **Zigbee2MQTT** | With the default base topic `zigbee2mqtt`. ZHA is **not** supported. |
| **A Zigbee IR blaster** | One that exposes `learn_ir_code`, `learned_ir_code` and `ir_code_to_send` in Zigbee2MQTT - see [Supported blasters](../usage/blasters.md). |
| **Packages enabled** | `homeassistant: packages: !include_dir_named packages` - the installer adds it for you. |

!!! tip "Check your blaster first"
    In Zigbee2MQTT open the blaster, go to **Exposes**, switch **learn ir code**
    on and press a key on your remote. If **learned ir code** fills in, ha-ir-learner
    will work with it.

The learner only talks MQTT, so it doesn't matter where Zigbee2MQTT runs
(add-on, container, separate LXC).
