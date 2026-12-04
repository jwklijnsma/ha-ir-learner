# ha-ir-learner

**Copy any infrared remote into Home Assistant: press a key on the remote, get a button.**

ha-ir-learner is a Home Assistant package for Tuya-style **Zigbee IR blasters**
(ZS06, UFO-R11, TS1201, HOBEIAN and friends) running on **Zigbee2MQTT**. Turn on
*IR learn mode*, point your remote at the blaster and press its keys one by one:
every key becomes a real `button` entity, grouped under a device *IR &lt;remote name&gt;*,
ready for dashboards, automations and voice assistants.

![IR Learner dashboard](assets/screenshots/ir-learner-dashboard.png)

## Features

- **Learn by pressing** - no copying codes from the Zigbee2MQTT front-end, no YAML per key.
- **Real button entities** - created with MQTT discovery and retained on the broker,
  so they survive restarts. One device per remote.
- **Full-length codes** - codes are read from the raw MQTT message, not from the
  `learned_ir_code` sensor, which Home Assistant cuts off at 255 characters.
- **Key order** - give the list of keys once (`power,vol_up,vol_down,...`) and the
  learner tells you which key to press next.
- **Works with blasters that have a learn *button*** - such as the HOBEIAN variant,
  next to the classic `learn_ir_code` switch.
- **Installer** for Home Assistant Container (Docker / Podman), Core and Proxmox
  LXCs: checks the config and rolls back on errors.
- **Dashboards included** - a learning dashboard and a 24-key RGB LED strip remote card.

![24-key LED strip remote as a dashboard card](assets/screenshots/led-strip-remote.png)

## How it works

```mermaid
flowchart LR
  R[Your IR remote] -- IR --> B[Zigbee IR blaster]
  B -- Zigbee --> Z[Zigbee2MQTT]
  Z -- "zigbee2mqtt/&lt;blaster&gt; {learned_ir_code}" --> HA[Home Assistant<br/>ir_learner package]
  HA -- "homeassistant/button/ir_&lt;remote&gt;_&lt;key&gt;/config (retained)" --> M[(MQTT broker)]
  M --> E[button.ir_&lt;remote&gt;_&lt;key&gt;]
  E -- "press: {ir_code_to_send}" --> Z
```

More detail in [How it works](reference/how-it-works.md).

## Quick start

=== "Home Assistant OS"

    1. Install the **File editor** (or **Studio Code Server**) add-on.
    2. Create `/config/packages/ir_learner.yaml` with the contents of
       [`packages/ir_learner.yaml`](https://github.com/jwklijnsma/ha-ir-learner/blob/main/packages/ir_learner.yaml).
    3. Add to `configuration.yaml`:
       ```yaml
       homeassistant:
         packages: !include_dir_named packages
       ```
    4. **Developer tools → Check configuration → Restart.**

=== "Container / Core / LXC"

    ```bash
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/install.sh)"
    ```

=== "Proxmox host"

    ```bash
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/proxmox-install.sh)"
    ```

Then set the **IR blaster** helper to your blaster's Zigbee2MQTT friendly name and
[learn your first keys](usage/learning.md).
