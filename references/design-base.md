# The design base

The look every screen starts from, and what the look-back judges it against. It follows Apple's own design guidance and the measurements of its web apps, so a finished screen may look like an Apple product. That is the aim: take the proportions, spacing, corners, grouped surfaces and control shapes as they are, and never soften one to look different.

**What wins.** A value the repo's design system settles in writing, then this file, then every other design skill. A brief for a new look or a redesign hands this file everything except the product's brand color, typeface and icon set.

**What never ships.** Apple's fonts, system symbols, logos and artwork. The product's typeface and icon set take their place; with none, the open-source face and icons the stack already loads; with no stack yet, one neutral open-source sans and one open-source icon set, named in the open questions.

**A page that sells** takes these values, colors and controls; its sections are the SECTION deck's and its headline sizes `typography`'s.

## Values

`--accent` is the product's brand color, and its hover, press and text steps come from the same ramp. With no brand color, the main action fills with `--ink` and its label takes `--page`, and the color goes in the open questions. The names are this file's: a build spec uses the repo's own, where the brand color is often `--primary`. Sizes are the wide frame's, then the phone's.

```css
:root {
  --page: #ffffff;      /* a table or reading text sits straight on it */
  --page-grouped: #f2f2f7; /* under white groups: settings, forms, details */
  --group: #ffffff;
  --sidebar: #f5f5f7;
  --selected: #e8e8ec;  /* the current sidebar item, a selected row */
  --fill: #eeeef0;      /* neutral buttons, search, a segmented control's track */
  --raised: #ffffff;    /* the current segment */
  --hairline: #e3e3e6;
  --field-line: #b9b9c0; /* a field's border */
  --ink: #1f1f1f;
  --ink-2: #5f5f65;     /* second lines, column headings, never body text */
  --good: #007a2d; --warn: #ad5700; --bad: #c81e1e; /* status words */
  --shadow-float: 0 8px 28px rgb(0 0 0 / .14), 0 1px 4px rgb(0 0 0 / .08);
}
@media (prefers-color-scheme: dark) {
  :root {
    --page: #000000; --page-grouped: #000000; --group: #1c1c1e; --sidebar: #1c1c1e;
    --selected: #343437; --fill: #2c2c2e; --raised: #48484a; --hairline: #38383a; --field-line: #7a7a80;
    --ink: #ebebeb; --ink-2: #bcbcc2;
    --good: #5fdc86; --warn: #ffb857; --bad: #ffa8a2;
  }
}
```

| Type | 1440 | 375 | Weight |
|---|---|---|---|
| Key figure | 34/41 | 34/41 | bold |
| Page title | 26/32 | 34/41 | bold |
| Section heading | 17/22 | 20/25 | semibold |
| Main text, a control's label | 15/20 | 17/22 | regular; semibold for a row's name and the main action |
| Reading text, three lines or more | 16/24 | 17/26 | regular |
| Second line, other table cells | 13/18 | 15/20 | regular |
| Column heading, footnote | 12/16 | 13/18 | semibold; regular |

One typeface in three weights. Tracking 0 up to 20px and `-0.02em` above. Figures are tabular.

- **Space:** 4, 8, 12, 16, 20, 24, 32, 40. Inside a group 8 to 12, between groups 32, content inset 40 on a wide frame and 20 on a phone.
- **Corners:** 8 for a row highlight or thumbnail, 16 for a group, 24 for a sheet, a full capsule for buttons, search and segmented controls. A shape inside another subtracts the padding between them, down to 8 at the least.
- **Heights:** 36 for a button or field at 1440 (32 for a small one), 44 on a phone. Rows are 44 with one line, 56 with a picture or a second line, 60 on a phone.

## Rules

**One loud thing.** The large bold title leads, or the one figure the person came for; on a phone, a title above that figure drops to the section heading step. Below it, a section heading and each row's name are semibold, and ink ranks the rest. What matters most sits top left; secondary detail is one press away.

**The answer leads.** Name the question the person opens the screen with, and make its answer the first thing after the title: first in the order, in `--ink` or its state's ink, never in `--ink-2`. A state and its amount are one phrase in one ink ("14 days late"), semibold when it calls for action.

**Content is flat; only controls float.** Two layers and no more. Rows, groups and figures carry no shadow. A menu, a popover and a sheet sit on `--group` with `--shadow-float`. In dark each takes a hairline all round, and a menu or popover sits on `--fill`. A bar fixed over scrolling content takes a hairline, and may be translucent: the surface at 75% with `backdrop-filter: saturate(1.8) blur(20px)`, solid under `prefers-reduced-transparency`.

**Group with one surface.** Related rows share one 16 corner group on `--page-grouped`, split by hairlines that start where the text starts. A big table needs no group: it runs the full content width on `--page` with a hairline between rows. Never a box inside a box.

**Color is rare.** The accent goes on the one main action, links in running text, the current tab on a phone, a switch or checkbox that is on, and the sidebar's icons. A status is a small glyph and a word in its own ink; under a heading that already has the glyph, the row keeps the words alone. Figures stay in `--ink`. If more than a few small spots are colored besides the sidebar's icons and the switches, take color off.

**One filled button.** The main action is a capsule filled with the accent, its label white or `#1f1f1f` in both modes, whichever has the higher Lc. The rest are capsules of the same height on `--fill`, or on `--group` where they sit straight on `--page-grouped`, or plain text. Buttons say a verb. A destructive action is `--bad` text on that same neutral capsule, never the accent fill, with Cancel before it.

**Icon buttons are the bare icon**, with an unseen 44 hit area on a phone and 28 on a wide frame, 24 apart.

**Switch views with a segmented control**: equal segments on a `--fill` capsule, seven at most, the current one a `--raised` capsule. The weight doesn't change. On a phone, views that don't fit at full size become separate capsules in a row that runs off the right edge with the next one half showing, the current one on `--ink` with `--page` text; none is dropped.

**Facts stay apart.** Each one gets its own column, line or gap. No dot, dash or slash joins two. No line repeats what the screen already shows.

**Forms:** the label above its field, the field as wide as its answer, the error directly beneath its field in words that say how to fix it. A field is `--group` with a `--field-line` border and an 8 corner. Settings are grouped rows, name on the left, value or control on the right; a switch or checkbox that is on takes the accent.

**Motion** answers a press, takes the `motion` skill's durations, can be interrupted, and stays off anything done many times a day. Reduced motion gets a fade.

**Words:** the fewest that work, in sentence case except in a field's error (`ui-patterns`). An empty screen says what will be here and gives the button that starts it.

**It is still a web page.** Real links, a working Back button, a visible focus ring (2px, the accent's step 8, 2px away) on everything the keyboard reaches, and a layout that holds at every width between the two frames. Draw no window frame, no traffic lights, no phone status bar.

**Contrast is APCA only:** Lc 75 for body text, 60 for other text, 45 for outline icons, 30 for solid icons; hairlines have no target. Steps keep their roles: 6 to 8 for borders, 9 and 10 for fills, 11 and 12 for text.

## Screens

A recipe gives way to a layout the brief or an earlier approval settled, and to one the part map gives a reason for. The values and rules above still hold there.

**List, 1440.** A 260 sidebar on `--sidebar`: the product's mark in its own color, then 36 high items with an 18 icon in the accent and a 15 label, the current one on `--selected` with an 8 corner. The content starts 40 in. First line: the title on the left; search (240 wide) and the main action on the right, both 36 high. Under it, the segmented control for the list's main split, every segment with its count, then any other filter as a neutral menu button.

Then the table. A 32 high heading row in `--ink-2`, 12 semibold, no band and no capitals; rows of 44 or 56. The name is 15 semibold. The other fact the person comes for, such as who has it, is 15 regular in `--ink`. The state sits next to them. Everything else is 13 `--ink-2`, figures right-aligned under right-aligned headings and in `--ink`. A value and what it means share one cell, the meaning on top and the value beneath in 13: "14 days late" over "3 Jul". Where one says it all, draw one. Columns take widths from their content and share what is left, so none floats alone. A heading sorts on press and shows its arrow only while it does. A row that opens ends in a chevron; a more icon appears only where the row has actions of its own.

A list people open to find what needs them is split into sections by state, the most urgent first: a 17 semibold heading with the state's glyph and its count, 32 above it and 8 below, under the table's one heading row. The section that needs action has its heading in the state's ink. Sorting then works inside the sections, and the row says the amount rather than the state again. A view that holds one state has no sections.

**List, 375.** No sidebar and no table. First line: the 34 title on the left, the main action as a labelled accent capsule on the right, 36 high and 44 to the touch. Then a full-width search, the row of views, and a neutral capsule naming the current sort ("Due date") ahead of the first view when the list can be sorted; other filters are neutral capsules after it. Then the rows on the page. A row reads left to right: the 44 picture, or its placeholder, at the top left where the list has pictures; beside it the name in 17 semibold, and under the name one second line in 15 `--ink`; the state or value at the trailing edge on the name's line with its date beneath; a chevron. The name gets the width: it wraps to two lines at most, and a long second line may run on beneath the state. Everything else waits on the screen the row opens. The hairline starts at the name. The product's sections sit in a bar fixed to the bottom edge, full width, five at most, an icon over a label, the current one in the accent; the bar is `--page` with a hairline on top, and the page is padded by its height. Settings and the account go behind one bare icon above the title. The same markup serves both widths: columns fold, nothing is drawn twice.

**Detail.** A back link naming the parent, the title, its status, the actions on the right. Then the key figure, then groups on `--page-grouped`: name and value rows, each group under its 17 semibold heading. On a wide frame a second column takes the short groups; on a phone they stack.

**Form or settings.** One column of groups, 640 at most and centered in the content area, the title on the column's left edge. The save action sits in the toolbar or at the end of the form, one place only.

**Sheet or confirm.** One at a time. A 24 corner surface, 480 wide, up from the bottom edge on a phone. The title asks the question, one line says what will happen, and the buttons sit at the trailing edge.

**Dashboard.** The one figure first, then groups in two columns, one on a phone. A chart sits in a group; its series colors are `dataviz`'s and don't count against *Color is rare*.

**Comparison table.** Columns stay at both widths. On a phone the table scrolls in its own frame with the first column pinned.

**Empty.** The same frame and title. The main action moves from the title's line into the content area, centered about 40% down: a line at the section heading step, one `--ink-2` line, the button. Search and filters wait until there is something to find.
