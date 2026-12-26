<!-- *Display sizes* and *Headline fit* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/craft.md`, `references/gate.md`, `references/system.md`, `references/layout-v4.md`, MIT © 2026 Leonxlnx. *Paragraph breaks* and the button-trim paragraph in *Text trimming with text-box* are adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0. -->
# Spacing and sizing

Where the type scale lives, the heading mapping, line-height for wrapping text and text trimming.

## Type scale

The project's scale, else the design base's (`${CLAUDE_PLUGIN_ROOT}/references/design-base.md` → *Values*): each role a bundle of size, line-height and weight, with a wide and a phone value.

## Heading hierarchy

```css
h1 { font-size: var(--text-title); }
h2 { font-size: var(--text-section); }
h3 { font-size: var(--text-body); }
```

In Tailwind, centralize the per-level classes in a component or `@layer base` rather than repeating them inline. The tag is for the outline and the size is for the rank: an app screen has one title, and its `h1` takes that step (`composition` → `reference/hierarchy.md`).

## Line-height for wrapping text

```css
/* Bad: card description at heading leading */
.card-description { line-height: 1.1; }

/* Good: it wraps to 3 lines, so it reads as body text */
.card-description { line-height: 1.4; }
```

## Display sizes

Past about `80px`, a short display line can close its leading to `0.88`-`0.96` and its tracking to `-0.03em`-`-0.045em`. At that size the default line box leaves a gap between lines wider than the gaps inside them, so the lines stop reading as one statement. Keep it to lines with few descenders; check that no descender touches the cap below. These are starting values: the project's scale wins.

## Headline fit

- The page's `h1` sets in two lines at most at every width, the narrowest phone (375px) included: a five-line headline pushes the message and the action off the first screen. Shrink the size on a phone before cutting words.
- A section `h2` sets in two lines on a desktop and three on a phone at most.
- A hero headline's fluid size (rem plus vw, `modern-css` → `reference/defensive.md`) tops out near `7vw` on a phone, so it shrinks instead of wrapping.
- A display size (about `80px` and up) is only for four words or fewer, or a name. A longer headline steps down to a heading size.
- The lead under a headline sits a step above body size, never at it, so it reads as part of the headline block.
- A brand name drawn beside the headline is smaller than it: the headline is the message.

Count the lines on the rendered page, not in the editor.

## Paragraph breaks

Mark a paragraph break with space between paragraphs or with a first-line indent, never both: each marks the break on its own.

## Text trimming with text-box

`text-box` takes which edges to trim (`trim-both`, `trim-start`, `trim-end`) and where. Name both edges, start then end. `cap`, `ex` and `alphabetic` need a second edge value, so `trim-start cap` is dropped and `trim-start cap text` is not.

| Keyword | Trims at |
| --- | --- |
| `cap` | The cap height (top) |
| `alphabetic` | The baseline (bottom) |
| `text` | The font's own text edge, keeping room for descenders |

```css
/* trim top and bottom */
.badge {
  text-box: trim-both cap alphabetic;
}

/* trim only the top */
.heading {
  text-box: trim-start cap text;
}

/* trim only the bottom */
.label {
  text-box: trim-end text alphabetic;
}
```

Supported in Chromium 133+ and Safari 18.2+, not yet Firefox. Unsupported browsers keep the default leading.

On a button, trim the label element (a `display: block` span), not the inline-flex button. Before the font loads, the trim follows the fallback's own cap height. Keep the fallback's generated metric overrides (`modern-css` → `reference/layout-shift.md`, *Fonts*), not a cap-height `size-adjust`: that changes line widths and moves the swap's shift into the line breaks. Then look at the result: a trimmed mixed-case label can still sit visually low.
