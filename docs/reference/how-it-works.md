# How it works

## Learning

1. **IR learn mode** on → script `ir_learn_arm` publishes
   `{"learn_ir_code": "ON"}` to `zigbee2mqtt/<blaster>/set` (and presses the
   *Blaster learn button entity* if set), and turns on **IR learner waiting for code**.
2. The blaster learns the key and Zigbee2MQTT publishes its state on
   `zigbee2mqtt/<blaster>` with `learned_ir_code`.
3. The automation **capture code and create button** listens on `zigbee2mqtt/+` -
   the raw MQTT message, because Home Assistant entity states are limited to 255
   characters and most IR codes are longer.
4. It publishes a **retained** MQTT discovery message on
   `homeassistant/button/ir_<remote>_<key>/config`:
   ```json
   {
     "name": "power",
     "unique_id": "ir_tv_power",
     "default_entity_id": "button.ir_tv_power",
     "command_topic": "zigbee2mqtt/<blaster>/set",
     "payload_press": "{\"ir_code_to_send\": \"<code>\"}",
     "device": {"identifiers": ["ir_remote_tv"], "name": "IR tv"}
   }
   ```
5. It clears **Next key name**, waits two seconds and arms the blaster again.

Two things make sure one key press creates exactly one button:

- **The last code is remembered** in `sensor.ir_learner_last_code`. Zigbee2MQTT sends the
  blaster's whole state again on every change - also when the learner arms it - so the
  previous `learned_ir_code` keeps coming back. Only a code that differs from the last
  one counts as a new key.
- **The *waiting* flag**: after a key is captured, nothing more is taken until the
  blaster has been armed again.

Speed: the blaster is armed again one second after each key, and every 15 seconds
while nothing comes in.

`default_entity_id` pins the entity ID to `button.ir_<remote>_<key>`. Without it,
Home Assistant puts the area name in front once the remote's device is in an area
(`button.office_ir_tv_power`), and dashboards and the key order would no longer find
the button.

## Pressing a button

The MQTT button publishes its `payload_press` to `zigbee2mqtt/<blaster>/set`, and the
blaster sends the code. Home Assistant doesn't need the learner for that: the buttons
keep working even if you remove the package.

## Where the codes are stored

On the MQTT broker, as retained discovery messages - not in Home Assistant's
`.storage`. Back them up with:

```bash
mosquitto_sub -h <broker> -u <user> -P <pass> -t 'homeassistant/button/+/config' -v -W 3 \
  | grep '"ir_' > ir-codes-backup.txt
```

and restore by publishing each line again with `-r` (retained).

## Entities

| Entity | Type |
|---|---|
| `input_text.ir_learn_blaster` | blaster friendly name |
| `input_text.ir_learn_native_button` | optional learn button entity |
| `input_text.ir_learn_remote` | remote name |
| `input_text.ir_learn_sequence` | optional key order |
| `input_text.ir_learn_key` | next key name |
| `input_boolean.ir_learn_mode` | learn mode |
| `input_boolean.ir_learn_waiting` | armed, waiting for a code |
| `counter.ir_learn_seq` | keys learned (used for `key_N` names) |
| `sensor.ir_learner_last_code` | length of the last code seen; the code itself is in its `code` attribute |
| `script.ir_learn_arm` / `script.ir_learn_forget` | arm the blaster / remove a key |
| `button.ir_<remote>_<key>` | one per learned key |
