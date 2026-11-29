---
toc: Locations and Descriptions
summary: Choosing the order exits appear in a room.
order: 5
aliases:
- exord
- exitorder
---
# Exit Order

Rooms normally list their exits alphabetically. If you can build, or you own the room, you can arrange the exits in whatever order you like.

`exitorder` - Shows the exits in their current order.
`exitorder/move <exit>=<position>` - Moves an exit to a numbered position.
`exitorder/up <exit>` - Moves an exit one place closer to the top.
`exitorder/down <exit>` - Moves an exit one place closer to the bottom.
`exitorder/top <exit>` - Moves an exit to the beginning of the list.
`exitorder/bottom <exit>` - Moves an exit to the end of the list.
`exitorder/reset` - Puts the room back in alphabetical order.

You can use the exit's name or alias with these commands. The shortcut `exord` works as well, and the same switches are available through `exits/order`, `exits/up`, `exits/down`, `exits/top`, `exits/bottom`, `exits/move` and `exits/reset`.

Exits that are not part of the saved order, such as exits opened after the order was set, appear after the ordered exits in alphabetical order.

> **Permission Required:** These commands require the build permission, or ownership of the room.
