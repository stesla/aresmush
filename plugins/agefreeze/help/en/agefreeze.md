---
toc: Demographics
summary: Numeric character ages that never change.
---

# Age Freeze

Ages are entered as plain numbers - `15`, `8`, whatever fits your game - and a character's age stays at whatever it was set to.  Nobody ages automatically, in chargen or afterwards.

`age <years>` - Sets your age.  Only whole numbers are accepted.

Staff with the `manage\_demographics` permission can also:

`age <name>=<years>` - Sets another character's age.
`agefreeze/set <name>=<age>` - Same thing, if your game aliases `age` elsewhere.
`agefreeze/freezeall` - Freezes every character who is still aging normally at the age they currently show.  Run this once after installing the plugin on an existing game.

The game also does that sweep by itself once a day, at 03:00 by default, so nobody quietly drifts back to aging.  Staff can change the time or switch it off in the `agefreeze` configuration.
