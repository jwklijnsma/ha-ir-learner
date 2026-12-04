# 24-key RGB LED strip remote

The small 24-key remote that comes with most RGB LED strips: brighter, dimmer,
off, on, R G B W, twelve colours, and flash / strobe / fade / smooth.

![24-key LED strip remote card](../assets/screenshots/led-strip-remote.png)

*The card while learning: 4 of 24 keys done, the next key to press underneath.
The other tiles appear as their keys get learned.*

## Learn it

1. **Remote name**: `led strip`
2. **Key order** - paste:
   ```text
   brighter,dimmer,off,on,red,green,blue,white,red_orange,light_green,light_blue,flash,orange,cyan,purple,strobe,amber,teal,magenta,fade,yellow,dark_cyan,pink,smooth
   ```
   That's the remote from left to right, top to bottom:

   | | | | |
   |---|---|---|---|
   | ☀︎+ brighter | ☀︎− dimmer | OFF | ON |
   | R | G | B | W |
   | red-orange | light green | light blue | FLASH |
   | orange | cyan | purple | STROBE |
   | amber | teal | magenta | FADE |
   | yellow | dark cyan | pink | SMOOTH |

3. Turn **IR learn mode** on and press the key that **Next key name** shows, one at a time.

## The card

[`dashboards/rgb-led-24-key-card.yaml`](https://github.com/jwklijnsma/ha-ir-learner/blob/main/dashboards/rgb-led-24-key-card.yaml)
lays the buttons out like the remote, with coloured tiles. Tiles appear as their keys
get learned, and a learn-mode switch shows at the bottom until all 24 are done.
Add it with **Edit dashboard → Add card → Manual**.

!!! note "Different remote name?"
    The card uses `button.ir_led_strip_*`. With another remote name, search and
    replace `ir_led_strip_` in the card.
