---
toc: Henshin Tutorial
summary: How to make and use transformation forms.
order: 6
aliases:
- henshin_tutorial
---
# Henshin Tutorial

A henshin form is a second identity with its own name, name color, short description, and description. It is a costume, not a new character: your real name, login, and alts never change. Only approved characters can create or use forms.

## Creating a form in game

1. Type `henshin/add <form name>`, for example `henshin/add Sailor Moon`.
2. Give it a name color: `henshin/set Sailor Moon=color/%xh%xw`.
3. Add a short description: `henshin/set Sailor Moon=shortdesc/A guardian in a sailor fuku.`
4. Add the full description: `henshin/set Sailor Moon=desc/A young woman with odango hair and a crescent moon brooch.`

You can change any of those later with another `henshin/set`, and remove the form with `henshin/delete Sailor Moon`.

## Creating a form in the portal

1. Log into the web portal.
2. Open **Play -> Henshin**.
3. Press **New Form**.
4. Give the form a name, pick a name color, and write its short description and description.
5. Press **Save Form**.

## Setting up your true form

Use `henshin/truecolor <color>`, for example `henshin/truecolor %xh%xm`, or press **Edit** on the **Base Form** card at the top of the form list in the portal. The editor on the right sets your true form's color, short description and description; the descriptions are your normal character descriptions. Leave the color field blank and save to clear it.

## Transforming

Press **Activate** next to a form in the portal, or type `henshin <form or number>` in game. The form's name replaces your name in `look`, poses, `who` and your profile, and `look` and poses use its name color. Its short description and description replace yours while you're transformed.

## Returning to normal

Press **Return to True Form** in the **Base Form** card, or type `henshin/off`, `henshin 0` or `henshin <your true name>`. Your real name and descriptions are put back exactly as they were.

## Editing

Select **Edit** next to any form in the portal, or use `henshin/set`. Renaming a form is fine; if you're currently wearing it, the new name takes effect immediately. Deleting the form you're wearing returns you to your true form first.
