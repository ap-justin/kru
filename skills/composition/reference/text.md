# Text

Relations. The type scale is the repo's, else the design base's (`${CLAUDE_PLUGIN_ROOT}/references/design-base.md` → *Values*). The other numbers a relation resolves to (measure, wrapping, size floors, numerals) are the `typography` skill's; each entry below says which half it keeps.

## Mixed sizes on one line share a baseline

**Default it corrects:** `align-items: center` on a row holding a large title and small actions or meta, so the baselines step.
**Check:** any row with two type sizes aligns on `baseline` (or `last baseline`).

## Prose keeps its measure inside a wider column

**Default it corrects:** a paragraph stretched to the width of the image, table or card beside it.
**Rule:** body text holds a capped measure even where its container is wider; content of mixed width in one column is normal. `typography` owns the number.
**Check:** no paragraph on the artboard runs past the cap `typography` sets.

## Text aligns to its reading direction

**Default it corrects:** a centred block of four lines, a centred row of feature blurbs where one runs long, justified text with rivers.
**Rule:** left-align (start-align) by default. Centre only headlines and short standalone blocks, two or three lines at most — where one of a centred set runs long, shorten the copy rather than switch alignment. Numbers compared down a column are right-aligned (`ui-patterns` → `reference/lists-and-rows.md` carries the digits). Justified text always ships with `hyphens: auto`.

## A metadata line gives each fact its own place

**Default it corrects:** a chain of facts on one line, joined by middle dots, any other separator or commas: `author · date · 4 min · category`.
**Rule:** each fact is its own element, set apart by a gap, a line or a column: a byline is an author, a date and a reading time with space between them. Facts that truly make one phrase are written as one ("Opened 3 days ago by Mara"). The full rule, which also covers error messages, notices and help text, and what to search for: `ui-patterns` → `reference/lists-and-rows.md` → *Each fact about an item gets its own place*.
**Check:** no meta line on the artboard, sample text included, joins facts with a character.

## Line-height tracks size and measure

**Default it corrects:** one `line-height: 1.5` everywhere — loose on a 48px headline, tight on a wide paragraph.
**Rule:** line-height is inverse to size — small text needs more, a large headline sits tighter — and proportional to measure: a narrow column takes the low end of the body range, a wide one the high end so the eye finds the next line. `typography` owns the values, and the `design-system` typography bundle binds them per step.
**Check:** the artboard's display type has a tighter line-height than its body text.
