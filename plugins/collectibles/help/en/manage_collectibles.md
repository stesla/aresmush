---
toc: ~admin~ Managing the Game
summary: Managing collectible items.
---

# Managing Collectibles

Only characters approved through chargen can use collectibles, in game or on the web portal. Staff
characters can create, edit, delete and assign items once they are approved themselves. The optional
`player_roles` list in `game/config/collectibles.yml` narrows access further; when it is empty, every
approved character has access.

`collectible/create <name>=<description>` - Creates a new collectible. The description is optional.
`collectible/edit <name>=<description>` - Changes a collectible's description.
`collectible/delete <name>` - Removes a collectible.
`collectible/assign <name>=<character>` - Gives a collectible directly to a character.
`collectible/release <name>` - Staff can release an item held by anyone.

Names are matched case-insensitively and must be unique. Color codes and ANSI escapes are stripped
from names when they are created, and descriptions are limited to 2000 characters. Collectibles can also be created, edited,
deleted and assigned from the web portal's Collectibles page.
