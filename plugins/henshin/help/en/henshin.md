---
toc: Henshin
summary: Magical girl transformation forms.
order: 5
aliases:
- henshin
- forms
- form
---
# Henshin

The 'Henshin System' lets you transform between your civilian and magical identities, a swell as potential monster of the week descriptions and other utilities!

Each form has its own name, name color, short description, and full description. Your true form can have its own name color, short description, and description too. You can use the commands below, or use the 'Henshin' page under 'Play' on the webportal.

## Commands

`henshin` - Lists your numbered base form and transformation forms. The form you're wearing is marked with a `*`.
`henshin <form or number>` - Shifts into a form, or `0` for your base form.
`henshin <your true name>` - Returns you to your true form.
`henshin/off` - Returns you to your true form.

`henshin/add <form>` - Creates a new, empty form.
`henshin/add <form>=<color>` - Creates a new form with a name color, e.g. `henshin/add Sailor Moon=%xh%xw`.
`henshin/set <form or number>=<field>/<value>` - Changes one field on a form.
`henshin/delete <form or number>` - Deletes a form. Deleting the form you're wearing returns you to your true form first.
`henshin/truecolor <color>` - Sets the name color used for your true form.

The fields for `henshin/set` are:

- `name` - Rename the form.
- `color` - Ares color code, e.g. `%xh%xm`.
- `shortdesc` - The short description shown in form lists and your profile.
- `desc` - The full description shown by `look` and on your profile.

## Examples

```
henshin/add Sailor Moon=%xh%xw
henshin/set 1=shortdesc/A guardian in a sailor fuku.
henshin/set 1=desc/A young woman with odango hair and a crescent moon brooch.
henshin/set 1=name/Sailor Moon Eternal
henshin/delete 1
henshin 0
henshin/truecolor %xh%xm
```

