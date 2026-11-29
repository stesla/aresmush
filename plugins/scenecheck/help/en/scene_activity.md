---
toc: ~admin~ Managing the Game
summary: Finding characters who haven't completed a scene recently.
aliases:
- scenecheck
---
# Scene Activity Report

> **Permission Required:** This command requires the Admin role or the permission: manage\_scene\_activity.

The scene activity report shows approved characters who haven't completed a scene within a configurable number of days. It's useful for checking who has gone quiet without having gone idle.

`scenecheck` lists characters whose most recent completed scene is older than the configured default (30 days unless changed).

`scenecheck <days>` checks a different period, e.g. `scenecheck 14`.

`scenecheck/warn` sends the configured warning mail to everyone on the list. `scenecheck/warn <days>` does the same using a different period.

A character counts as having completed a scene if they were the organizer or a participant on a scene that was stopped. Scenes in the trash are ignored.

## Configuration

Configure the plugin under Admin -> Setup -> Game Config -> scenecheck, or edit `game/config/scenecheck.yml`.

* `days` - Default number of days for the report.
* `include_npcs` - Whether to include NPCs (default false).
* `include_unapproved` - Whether to include unapproved characters (default false).
* `exempt_roles` - Roles to skip entirely, e.g. `admin` or `guest`.
* `exempt_characters` - Character names to skip, case-insensitive.
* `new_char_grace_days` - Characters who have never completed a scene are skipped until this many days after approval. 0 disables the grace period.
* `warning_subject` - Subject for `scenecheck/warn`.
* `warning_message` - Body for `scenecheck/warn`. Supports `%{days}` and `%{count}`.
* `permissions` - Registers the `manage_scene_activity` permission so it can be granted to a role with `role/permission`.

## Web Portal

The same report is available on the web portal at `/scene-activity`. The portal page is restricted to admins and coders, and the game also checks the `manage_scene_activity` permission before returning any data.
