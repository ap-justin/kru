# Date Input

A date typed one segment at a time. It takes and submits one ISO string, such as `2026-11-02`, whatever order the locale shows. It has no range mode, so build a range from two inputs. For a calendar beside the field, use Date Picker; for a time alone, Time Input.

## Example · a stay, from and to

```tsx
import { DateInput } from "@ui-sdk/react/date-input"
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { useState } from "react"

export function StayDates({ locale }: { locale: string }) {
  const [from, setFrom] = useState<string | null>(null)
  const [to, setTo] = useState<string | null>(null)
  return <fieldset>
    <legend>Stay</legend>
    <Field name="from">
      <FieldLabel>From</FieldLabel>
      <DateInput locale={locale} value={from} defaultValue={null} onValueChange={setFrom} min="2000-01-01" required />
      <FieldError />
    </Field>
    <Field name="to">
      <FieldLabel>To</FieldLabel>
      <DateInput locale={locale} value={to} defaultValue={null} onValueChange={setTo} min={from ?? "2000-01-01"} required />
      <FieldError />
    </Field>
  </fieldset>
}
```

`DateInput` draws its own segments. Pass children only to change how a segment renders. `min` on the second date is enough to compare the two. Adding `max` to the first as well marks both fields as wrong for one mistake.

Pass the locale the server rendered the page with. Without it, the server's HTML shows a US date and the page changes to its own language's order once it hydrates.

## Example · save without a button

```tsx
export function DueDate({ due, onSave }: { due: string | null; onSave: (due: string | null) => void }) {
  const [refused, setRefused] = useState(false)
  return <form
    onBlur={(event) => {
      const form = event.currentTarget
      if (form.contains(event.relatedTarget) || form.contains(document.activeElement)) return
      const valid = form.matches(":valid")
      setRefused(!valid)
      if (valid) form.requestSubmit()
    }}
    onSubmit={(event) => {
      event.preventDefault()
      setRefused(false)
      const value = new FormData(event.currentTarget).get("due")
      onSave(value ? String(value) : null)
    }}
  >
    <Field invalid={refused || undefined}>
      <FieldLabel>Due date</FieldLabel>
      <DateInput name="due" locale="en-GB" defaultValue={due} min="2000-01-01" />
      <FieldError>Enter a full date, 1 January 2000 or later.</FieldError>
    </Field>
  </form>
}
```

Render it as `<DueDate key={task.id} due={task.due} onSave={…} />`. Without the `key`, the next record shows the last one's date, and leaving the field saves it there. Pass `due` as `2026-11-02`: a timestamp ending in `Z` shows as empty, and leaving the field then saves `null`.

- It saves when focus leaves the date, and on Enter. Switching to another window doesn't count as leaving, hence the `document.activeElement` check: the date may be half typed.
- A cleared date saves `null`. One with an empty segment, or one before `min`, shows the message and isn't saved.
- Write one `FieldError` for every problem: `invalid` on the `Field` turns off each one with a `match`.
- It also saves a date that didn't change, so make the save safe to repeat.
- Check with `:valid`. `checkValidity()` pulls focus back into the date, and a keyboard user can't leave.

## Values and forms

- **Don't save from `onValueChange`.** It runs after each segment, so typing `15/03/1999` over `02/11/2026` reports `2026-11-15` and `2026-03-15` on the way. Save from the form.
- **The value can be out of range.** `onValueChange` reports a date outside `min` and `max`, or an `unavailable` one. The input is marked `data-invalid` and its form won't submit.
- **A year typed as `26` is the year 26.** The value is `0026-11-02`, and without a `min` the form submits it. Give every date a `min`, the earliest day your product accepts, so the form refuses it.
- **A day that doesn't exist becomes another day, with no message.** `31/04/2026` in `en-GB` submits `2026-04-30`, and `02/30/2026` in `en-US` submits `2026-02-03`. Where a wrong day matters, show the chosen date in words beside the field.
- **A date with an empty segment is `null`.** The form submits an empty string for an empty field, and refuses to submit one with only some segments filled, even without `required`. Setting `value` to `null` empties a full date but leaves a partly filled one as it is; call `clear()` on a controller to empty that.
- **Messages for `FieldError`'s `match`:** `valueMissing`, `badInput` (only some segments filled), `rangeUnderflow` (before `min`), `rangeOverflow` (after `max`) and `customError` (unavailable). The segment inputs' own `validity` reports `customError` for the last four, so go by this list.
- **Screen readers say "Empty" on an empty segment in every language.** To translate it, draw the segments yourself and pass `aria-valuetext` to the empty ones.
- With `granularity="minute"`, the value is `2026-11-02T14:30`, with no time zone. Send the zone in a field of its own when the server needs an instant.
- `disabled` leaves the value out of the form. `readOnly` submits it.

## Style

Style the root as the field's box. `[data-type="literal"]` is the text between segments, and `data-empty` marks a segment showing its placeholder. For the error color, style `data-invalid` on the `Field`, which appears together with the message. The date's own root sets `data-invalid` as soon as a full date breaks a rule, before any message shows.

## Check

Click the label: the first segment takes focus. Type a date without separators, then paste `2026-11-02` into any segment. Press Up on a month, then Backspace: the value is `null`. Submit an empty date, one with an empty segment and one with the year typed as `26`: each required field refuses with its own message. Submit a valid one in a second locale: the form data is the same ISO string. If it saves without a button, type over a full date and leave: one save, with the last date.
