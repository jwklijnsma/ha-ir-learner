# Learn keys

![Setup helpers](../assets/screenshots/setup-card.png)

## The helpers

| Helper | What it is for |
|---|---|
| **IR blaster** | Zigbee2MQTT friendly name of the blaster. Set once. |
| **Blaster learn button entity** | Optional - only for blasters whose *learn* control is a button entity, see [Supported blasters](blasters.md). |
| **Remote name** | Name of the remote you're copying (`tv`, `led strip`, `soundbar`). All its keys go under the device *IR &lt;remote name&gt;*. |
| **Key order** | Optional - comma-separated key names in the order you'll press them. |
| **Next key name** | Name for the next key you press. Empty = `key_1`, `key_2`, … |
| **IR learn mode** | On = the blaster is listening. Turns itself off after 10 minutes. |

## Learn, one key at a time

1. Fill in **Remote name**.
2. Type the name of the key you're about to press in **Next key name**, e.g. `power`.
3. Turn **IR learn mode** on. The blaster's LED lights up.
4. Hold the remote **5-10 cm** from the blaster and press the key **once**, briefly.
5. A notification says *IR learned: tv / power* and a button
   `button.ir_tv_power` appears. The blaster is armed again for the next key.
6. Type the next name, press the next key - and so on. Turn learn mode off when done.

!!! tip "Don't hold keys down"
    Holding a key makes many remotes send a *repeat* code, which is what gets learned
    and doesn't work later. A short press is best.

## Learn a whole remote with a key order

Fill in **Key order** once, for example:

```text
power,mute,vol_up,vol_down,ch_up,ch_down,input
```

Turn **IR learn mode** on: **Next key name** fills itself with the first name that
has no button yet. After each learned key it moves on to the next one, so you only
press keys in that order. Keys that already exist are skipped - so to redo one key,
[forget it](#forget-a-key) and turn learn mode on again.

The [24-key RGB LED strip example](../examples/rgb-led-24-key.md) has a ready-made key order.

## Forget a key

Run the script **IR learner - forget a learned key** (Developer tools → Actions):

```yaml
action: script.ir_learn_forget
data:
  remote: tv
  key: power
```

This removes the retained discovery message, so the button disappears and stays gone
after a restart.

## Rename a key

Rename the entity in Home Assistant (**Settings → Entities**) - that keeps working.
Or forget the key and learn it again under the new name.
