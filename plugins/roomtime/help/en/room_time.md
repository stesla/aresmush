---
toc: ~admin~ Building
summary: Toggling the IC and OOC time displays shown in a room.
aliases:
  - roomclock
---
# Room Time Display

Rooms normally show both the current OOC time and the game's IC date/time in the header, like this:

```
Monday, October 28  7:42 PM ~ Day 12 of Autumn, Year 3
```

The `roomtime` command lets you hide either clock for a particular room. This is a room setting, so it applies to everyone who looks at the room, not just you.

`roomtime` - Shows the current IC and OOC time display settings for the room you're in.
`roomtime/ic` - Toggles the room's IC time display on or off.
`roomtime/ooc` - Toggles the room's OOC time display on or off.

Hiding both leaves only the room name and description in the header. Rooms default to showing both times. This is useful for rooms where the clock is distracting or doesn't make sense, such as flashback scenes or timeless locations.

Only builders and the room's owners can change these settings.

See also: `help ictime`, `help ooc_time`, `help rooms`.
