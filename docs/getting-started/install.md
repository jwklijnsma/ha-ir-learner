# Install

ha-ir-learner is one file: [`packages/ir_learner.yaml`](https://github.com/jwklijnsma/ha-ir-learner/blob/main/packages/ir_learner.yaml).
Pick the way that fits your install.

## Home Assistant OS / Supervised

1. Install the **File editor** or **Studio Code Server** add-on.
2. Create the folder `/config/packages/` and in it the file `ir_learner.yaml`
   with the contents of the package.
3. Make sure `configuration.yaml` has:
   ```yaml
   homeassistant:
     packages: !include_dir_named packages
   ```
   If you already have a `homeassistant:` block, add only the `packages:` line under it.
4. **Developer tools → YAML → Check configuration**, then **Restart**.

## Container (Docker / Podman) or Core

Run the installer on the machine (or in the LXC) where Home Assistant runs:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/install.sh)"
```

or from a clone:

```bash
git clone https://github.com/jwklijnsma/ha-ir-learner
bash ha-ir-learner/scripts/install.sh               # finds the config dir
bash ha-ir-learner/scripts/install.sh /srv/hass      # or name it
```

The installer:

1. finds the config folder - from the `/config` mount of a running `home-assistant`
   container (Docker or Podman), or from the usual Core paths;
2. backs up `configuration.yaml` (`configuration.yaml.bak-<time>`);
3. writes `packages/ir_learner.yaml` and enables packages if needed;
4. runs Home Assistant's own `check_config` - and **rolls everything back** if the
   package has errors;
5. restarts Home Assistant (a `home-assistant` / `homeassistant` systemd unit if
   there is one, otherwise the container). Set `HA_NO_RESTART=1` to skip that.

## Proxmox VE (Home Assistant in an LXC)

On the Proxmox host:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/proxmox-install.sh)"
# or with the container ID:
bash proxmox-install.sh 119
```

It finds the LXC whose name contains *homeassistant* / *hass*, copies the
installer in with `pct push` and runs it there.

## After installing

1. **Settings → Devices & services → Helpers**, search for `IR`.
2. Set **IR blaster (Zigbee2MQTT friendly name)** to your blaster's name, exactly as
   Zigbee2MQTT shows it (spaces allowed).
3. Optional: add the [IR Learner dashboard](../usage/dashboards.md).
4. [Learn your keys](../usage/learning.md).

## Update

Run the installer again (it overwrites the package and keeps a `.bak` copy), or
replace the file by hand and restart. Learned buttons are not touched: they live
on the MQTT broker.

## Uninstall

1. Optional: remove learned buttons first (see [Forget a key](../usage/learning.md#forget-a-key)).
2. Delete `packages/ir_learner.yaml` and restart.
