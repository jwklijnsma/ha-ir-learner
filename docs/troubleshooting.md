# Troubleshooting

??? question "The blaster's LED doesn't light up when I turn learn mode on"
    - Check **IR blaster** is the exact Zigbee2MQTT friendly name.
    - Your model may need its learn **button** pressed: set
      **Blaster learn button entity** ([Supported blasters](usage/blasters.md)).
    - Try **learn ir code** in the Zigbee2MQTT front-end - if that doesn't work either,
      the blaster isn't reachable (battery, Zigbee range).

??? question "The LED lights up but no button appears"
    - Is **IR learn mode** still on, and **waiting for code** on? Learning only creates
      a button in learn mode - pressing the blaster's own learn button by hand doesn't.
    - Does Zigbee2MQTT show a new **learned ir code** after the press? If not, hold the
      remote closer (5-10 cm) and press shorter.
    - MQTT discovery must be on in the MQTT integration (default prefix `homeassistant`).

??? question "A button is there but the device doesn't react"
    - The key was probably held too long and a repeat code was learned. [Forget the key](usage/learning.md#forget-a-key) and learn it again with a short press.
    - Some devices need the blaster to point at them: IR needs line of sight.

??? question "Several buttons send the same code"
    Versions before 0.2.0 took the blaster's old code again each time it was armed.
    Update, then remove the extra buttons with
    [Forget a key](usage/learning.md#forget-a-key) and learn those keys again.

??? question "I got key_2, key_3 … instead of names"
    No **Next key name** was set. Rename the entities, or forget them and use a
    [key order](usage/learning.md#learn-a-whole-remote-with-a-key-order).

??? question "Next key name doesn't fill in from the key order"
    It only fills in while learn mode is on and **Next key name** is empty, and it
    skips keys that already have a button for the current **Remote name**.

??? question "The config check fails after installing"
    The installer rolls back by itself. Run
    `python -m homeassistant --script check_config -c <config>` to see the message,
    and open an [issue](https://github.com/jwklijnsma/ha-ir-learner/issues) with it.
