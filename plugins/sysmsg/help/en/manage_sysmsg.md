---
toc: ~admin~ Managing the Game
summary: Changing the %% marker on system messages.
aliases:
- sysmsg
---
# The System Message Marker

AresMUSH puts a marker in front of system/status messages so they stand out from poses, pages and other player chatter:

```
%% You are now AFK.
%% Character set to approved.
%% You can't do that.
```

The marker is set by the `sysmsg` plugin, in the `marker` setting in the game config:

```yaml
sysmsg:
  marker: "%%"
```

| Setting            | What players see            |
| ------------------ | --------------------------- |
| `marker: "%%"`     | `%% You are now AFK.`       |
| `marker: "--"`     | `-- You are now AFK.`       |
| `marker: "[System]"` | `[System] You are now AFK.` |
| `marker: ""`       | `You are now AFK.`          |

A blank marker turns the marker off and leaves no extra space behind it.

You can put color codes in the marker, like `"%xh%xy>>"` for a bold yellow arrow.  A literal percent sign has to be written as `\%`.  Because of how the game renders colors, a color code in the marker colors the whole message line, not just the marker.

The marker only applies to system/status messages.  Other places where `%%` shows up - like the separator lines in scene poses - are not system messages and are left alone.

Clients using the screen reader setting already get a `System:` label instead of a marker, and that's left unchanged.
