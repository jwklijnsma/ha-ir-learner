# Dashboards and using the buttons

## IR Learner dashboard

[`dashboards/ir-learner.yaml`](https://github.com/jwklijnsma/ha-ir-learner/blob/main/dashboards/ir-learner.yaml)
is a small dashboard for learning: it shows which key to press next, the setup
helpers and every learned key.

1. **Settings → Dashboards → Add dashboard → New dashboard from scratch**, title *IR Learner*.
2. Open it, **⋮ → Edit dashboard → ⋮ → Raw configuration editor**.
3. Paste the file and save.

![IR Learner dashboard](../assets/screenshots/ir-learner-dashboard.png)

## A remote on your dashboard

Every learned key is a normal `button` entity - add it to any card. A **tile** card
that presses the button on tap:

```yaml
type: tile
entity: button.ir_tv_power
name: Power
icon: mdi:power
hide_state: true
tap_action:
  action: perform-action
  perform_action: button.press
  target:
    entity_id: button.ir_tv_power
```

Put tiles in a `grid` with as many columns as your remote has, and you get a
remote that looks like the real one - see the
[24-key LED strip card](../examples/rgb-led-24-key.md).

!!! tip "Show keys only once they're learned"
    Wrap each tile in a `conditional` card with
    `condition: state, state_not: unavailable` - tiles for keys you haven't learned yet
    stay hidden instead of showing *Entity not available*.

## In automations

```yaml
actions:
  - action: button.press
    target:
      entity_id: button.ir_led_strip_on
```

Voice assistants can press them too ("press LED strip on").
