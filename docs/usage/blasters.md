# Supported blasters

Anything Zigbee2MQTT exposes with **learn_ir_code**, **learned_ir_code** and
**ir_code_to_send**. Known to work:

| Blaster | Learn control in Home Assistant | What to set |
|---|---|---|
| Tuya **ZS06** / TS1201 (USB) | switch `learn_ir_code` | only **IR blaster** |
| Moes **UFO-R11** (battery) | switch `learn_ir_code` | only **IR blaster** |
| **HOBEIAN** "Smart IR remote switch" | **button** `…_learn_ir_code` | **IR blaster** and **Blaster learn button entity** |

## Blasters with a learn button

Some variants (for example HOBEIAN) show *learn* in Home Assistant as a **button**
(e.g. `button.office_ir_reader_switch_learn_ir_code`) instead of an ON/OFF switch,
and don't start learning from the `{"learn_ir_code": "ON"}` message alone.

Put that button's entity ID in **Blaster learn button entity**. Whenever the learner
arms the blaster it then also presses that button - so **IR learn mode** works the
same as with the other models. Pressing the button by hand still learns a code in
the blaster, but no Home Assistant button is created then: always use **IR learn mode**.

## Find the friendly name

Zigbee2MQTT → **Devices**: the name in the first column, e.g. `living room ir`.
In Home Assistant the blaster's device has the same name.

## Not working with yours?

Open an [issue](https://github.com/jwklijnsma/ha-ir-learner/issues) with the
model, and what Zigbee2MQTT shows under **Exposes** and **State** after learning a key.
