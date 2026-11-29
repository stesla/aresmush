---
toc: IC Calendar
summary: In-character calendar of holidays, terms, seasons and other date ranges.
order: 1
---
# IC Calendar

The IC calendar tracks in-character holidays, school terms, seasons, festivals and
other date ranges. Staff maintain it; everyone can read it.

The calendar is a single year of dates, so every date is a month and a day:
nothing on it asks for or shows a year. Dates use the game's date format (from
`datetime.yml`), `MM/DD`, or a month name with a day. When the ictime plugin
defines IC month names, the calendar displays those names.

## Viewing

    calendar                Upcoming and ongoing entries
    calendar/all            Every entry
    calendar <#>            Details for one entry

Entry numbers come from the calendar's own order, so the number shown by
`calendar/all` is the one to use with `calendar <#>`.

## Staff Commands

These require the `manage_ic_calendar` permission (admins always have it):

    calendar/add <name>=<start date>
    calendar/add <name>=<start date> to <end date>
    calendar/add <name>=<start date> to <end date>=<description>
    calendar/annual <name>=<start date> to <end date>=<description>
    calendar/rule <name>=<floating date>=<description>

    calendar/edit <#>/<field>=<value>
    calendar/delete <#>

`calendar/annual` creates an entry that repeats every year - use it for
holidays, school terms and seasons that come around again. You can also change
an existing entry with `calendar/edit <#>/repeat=yes` (or `no`).

## Floating Dates

A date can be fixed (`03/01`) or floating: give the weekday instead of the day
and the calendar works out the date.

    third saturday of march
    last friday of october
    2nd tuesday of november

`first` through `fifth`, `last`, or a number with `st`/`nd`/`rd`/`th` all work,
and month names can be abbreviated (`mar`, `nov`). Floating entries always
repeat every year, and either side of a range can float:

    calendar/rule Thanksgiving=fourth thursday of november=A feast at noon.
    calendar/annual Homecoming=second saturday of october to third sunday of october

Fields for `calendar/edit`:

- `name` - the entry's name
- `start` - start date (a month and day)
- `end` - end date, or `-` to make it a single-day entry
- `description` - details, or `-` to clear
- `category` - one of the categories in `ic_calendar.yml`, or `-` to clear
- `repeat` - `yes` to repeat every year, `no` for a one-time entry
- `rule` - a floating start date such as `third saturday of march`, or `-` to
  clear the rule and keep the day it currently falls on
- `endrule` - a floating end date, or `-` to clear it

## Examples

    calendar/add Founders' Day=03/01=Parade at noon, feast in the evening.
    calendar/annual Founders' Day=03/01=Parade at noon, feast in the evening.
    calendar/annual Spring Term=03/01 to 05/15=Classes are in session.
    calendar/rule Thanksgiving=fourth thursday of november=A feast at noon.
    calendar/add Summer Festival=06/20 to 06/22
    calendar/edit 4/end=06/25
    calendar/edit 4/category=festival
    calendar/edit 4/repeat=yes
    calendar/edit 4/rule=last friday of october
    calendar/edit 4/endrule=first sunday of november
    calendar/delete 4

A range like `12/20 to 01/05` correctly carries over the end of the year, so a
winter break does not need any special handling. A year typed by habit is
ignored.

## Web API

The plugin also exposes calendar data to the web portal:

- `icCalendar` - all entries, optionally filtered by `category`
- `icCalendarEntry` - one entry, by `entry_id`
- `createICCalendarEntry` - staff only
- `editICCalendarEntry` - staff only
- `deleteICCalendarEntry` - staff only

Staff can add, edit and delete entries from the portal's calendar page as well
as in game.
