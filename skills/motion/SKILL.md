---
name: motion
description: Build-side motion craft — load it when adding or changing an enter, exit, layout change, gesture or transition in code. Decides whether it should animate at all, then gives the values and recipes for transitions, springs, enters and exits, icon swaps, shared layout animation, animated height, drag, clip-path and performance.
user-invocable: false
---

<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-motion/`, adapted, with
     three sections of `emilkowalski/skills` (main, sha 82d613b) → `skills/emil-design-eng/`: two upstreams, one value set (Emil Kowalski's,
     as `skills/review-animations/STANDARDS.md` states it), under `references/design-base.md` → *Motion*, whose times and curves
     win. Its table replaces the duration rows and two of the curves; the press shrink is out and a stagger needs asking for.
     Base: `jakubkrehel/skills` → `skills/better-motion/`, MIT © 2026 Jakub Krehel
       (`LICENSE` in this directory, verbatim). SKILL.md and every reference file (`reference/`: `transitions`, `enter-exit`,
       `layout-animation`, `icon-transitions`, `drag`, `performance`, `slow-motion`, `reporting`) come from it, adapted.
       Left upstream: `agents/openai.yaml` (Codex listing metadata).
     Added: `emilkowalski/skills` (main, sha 82d613b; was 6bf2443) → `skills/emil-design-eng/`, MIT (`LICENSE-emilkowalski`, verbatim).
       From it: the frequency table, the easing decision order and curves, the duration table (*Values*), the clip-path recipes
       (`reference/clip-path.md`), the gesture physics (`reference/drag.md` → *Gesture physics*), the performance notes
       (`reference/performance.md` → *Performance notes*) and the Before / After / Why finding shape. Dropped: the course plug
       (*Initial Response*), the Sonner and taste essays, spring-driven mouse tracking, 3D transforms, the tooltip skip-delay recipe;
       the audit side keeps them in `review-animations/STANDARDS.md`.
     TEAM-ADAPTED, not verbatim:
     - one value set, Emil's: every upstream value that differed is rewritten to it — press scale and its duration, enter-from
       scale, easing (the custom curves and the easing decision), durations, springs (bounce only for
       drag and playful surfaces; a tween everywhere else), stagger, and a control used all day (no animation, not close-only).
       Neither author cites measurements, so the tie went to the set `review-animations`, `improve-animations` and
       `find-animation-opportunities` already review against.
     - correction the other way: Motion's `x` / `y` / `scale` are hardware accelerated (motion.dev/docs/performance), and
       Emil's 82d613b note agrees from `motion` 14.2; `reference/performance.md` carries that bound and the main-thread list,
       and never rewrites `x` / `y` into a `transform` string on 14.2+.
     - sibling routes: `better-accessibility` → `accessibility-review`, `better-ui` → `ui-polish`, `better-layout` → `composition`;
       `better-interface`'s orchestration is dropped from `reference/reporting.md`.
     - adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f, Apache-2.0), not upstream, so a re-sync keeps them: one authored moment per page
       (How often it is seen); hover moving a child, content visible at rest, unseen loops pausing and interrupted-gesture
       cleanup in `reference/transitions.md`, `enter-exit.md`, `performance.md` and `drag.md`.
     - adapted from `Leonxlnx/taste-skill` (main, sha bada7b7, MIT © 2026 Leonxlnx), no values taken: `reference/scroll.md`, the
       scroll-reveal guard, one loop in view and the true-pair wipe in `enter-exit.md`, `performance.md` and `clip-path.md`.
     - `Jakubantalik/transitions.dev` (sha c9e1950), techniques only: comments atop `transitions.md`, `enter-exit.md`,
       `drag.md`; the focus-ring and spinner clauses.
     Also from `emilkowalski/skills` (main, sha 82d613b): `skills/choreograph/` → `reference/choreography.md` +
       `choreography-recipes.md`, and `skills/gestures/` → `reference/gestures.md`, vendored (their headers list the edits).
     re-sync: re-download the pinned upstream folders (https://github.com/jakubkrehel/skills, https://github.com/emilkowalski/skills),
     diff against this copy, re-apply the adaptations above. -->

# Motion

This skill decides whether an element should move and gives the values and recipes for when it should. It covers transitions, springs, enters and exits, icon swaps, shared layout animation, animated height, drag, clip-path and performance.

## The design base sets the values

`${CLAUDE_PLUGIN_ROOT}/references/design-base.md` → *Motion* gives the time and curve for everything in its table. Those win over every value in this skill, its reference files and the three animation skills beside it: read a recipe here for how to build the movement, and put the base's time and curve in it. A repo's own written motion values win over both.

## Less motion, exact values

The first question is whether to animate at all, and the answer is often no. Add motion where the request asks for it or a principle here calls for it. Removing an animation is a valid fix.

The values come in two kinds. The base's table and the stagger range are exact. The scale and distance tables are starting points for desktop web. Adjust them by eye for the element's size and the distance it travels.

Keep the project's motion library, tokens and curves, and match its motion language wherever no principle here gives a value. A deliberate and consistent project convention is a preference and not a finding. That covers a value too, so a project that presses to `0.95` on every button keeps it. The same detail done two ways within the project is a finding.

The reduced-motion requirement, pause controls and the single-pointer alternative to a drag belong to `accessibility-review`. Surfaces, icon weight and color and hover gating belong to `ui-polish`. The layout an animation moves between belongs to `composition`. Auditing existing motion is `review-animations` and `improve-animations`, and naming a vaguely described effect is `animation-vocabulary`.

## How often it is seen decides whether it moves

| Frequency | Decision |
| --- | --- |
| 100+ times a day (keyboard shortcuts, a command palette, a context menu) | No animation, open or close |
| Tens of times a day (hover effects, list navigation, a tab's content) | Remove it, or a transition of `150ms` or less on `opacity` or `background-color` |
| Occasional (modals, drawers, toasts) | Standard animation |
| Rare or first time (onboarding, a success state, an empty state, a celebration) | Can add delight |

Never animate a keyboard-initiated action. A tab's indicator may still travel between tabs. See [transitions.md](reference/transitions.md#high-frequency-motion).

A page gets one authored motion moment at most; the same fade-and-rise on every section is not one. A section held while the page scrolls: [scroll.md](reference/scroll.md).

A menu people open many times a day opens and closes at once. A context menu and a command menu count, and a menu on a settings page does not. Reserve expressive motion for the rare moments.

Every animated state change also leaves a static cue in the form of a color, icon or label. Motion is never the only feedback channel.

## Transitions, not keyframes, for interactive state

Drive interactive state changes with CSS transitions or a motion library's springs, which retarget when the user reverses mid-flight. Keyframes run a fixed timeline and cannot reverse, so reserve them for sequences that run once. See [transitions.md](reference/transitions.md).

## Duration follows size

The base's table has the times; these are the ones it leaves out:

| Element | Enter |
| --- | --- |
| A small floating drawer | `200ms` |
| Marketing and explanatory motion | Can be longer |

Outside the base's table, an exit runs about a third shorter than its enter.

## Ease out, and move on a curve

| The element | Easing |
| --- | --- |
| Enters or exits | `ease-out`, except a sheet or dialog (next row) and a toast, which takes `ease` |
| Moves or morphs on screen, or is a sheet or dialog opening or closing | `--ease-move`; a small sliding part or an accordion takes `ease` |
| A hover or color change | plain `ease-out` |
| Constant motion such as a marquee, a progress bar or a spinner | `linear` |
| Anything else | `ease-out` |

Never `ease-in` on UI. It starts slow, which delays the moment the user watches most. The built-in CSS easings are too weak for deliberate motion, so keep two custom curves as the project's tokens, extending the ones it already has:

```css
--ease-out: cubic-bezier(0.23, 1, 0.32, 1);       /* menus and other small enters and exits */
--ease-move: cubic-bezier(0.15, 0.05, 0.25, 1);   /* sheets, dialogs and on-screen movement */
```

Motion takes the same curves as `ease: [0.23, 1, 0.32, 1]`. A color or opacity change never takes a spring, since nobody can see the difference. Find a curve at [easing.dev](https://easing.dev/) or [easings.co](https://easings.co/) and never hand-roll one.

## Springs are for gestures, and bounce is rare

A spring imitates a physical object and keeps its velocity when interrupted, so it fits a drag, a gesture the user can reverse mid-flight and a playful surface. Everything else, including a sheet opening, a tab indicator and an icon swap, takes a tween with the curve above.

Write a spring as `{ type: "spring", duration: 0.5, bounce: 0 }`. Motion's duration-based spring bounces by default, so always state the bounce. It is `0`, or `0.2` when the release carried a flick; only a playful surface goes to `0.3`.

Where one surface shares a transition, set it once on `MotionConfig` and leave `transition` off the children. See [transitions.md](reference/transitions.md#one-transition-for-the-surface).

## Scale shrinks as the element grows

A tooltip, dropdown or popover enters from `0.95` to `0.97` and opacity `0`. A modal or panel enters from `0.97`, because a large surface scaling from `0.9` changes too much of the screen. Never enter from `scale(0)`, since nothing in the real world appears from nothing. An exit stops at `0.97` or at its enter value, never lower.

## Scale from the trigger

Set `transform-origin` toward the element that opened the popup, never the default center. Base UI and Radix publish that side as a CSS variable. A badge or indicator in a corner scales from that corner. A dialog centered on the screen keeps the center. See [enter-exit.md](reference/enter-exit.md#origin-from-the-trigger).

## Movement shows where it came from

Travel only far enough to show direction:

| Movement | Distance |
| --- | --- |
| A text swap | `4px` |
| A page transition the brief or design system asks for | `8px` |
| Most elements; a menu, popover or tooltip grows in place instead | `8px`–`32px` |
| Sheets and side panels | Up to `70%` of their own width or height |

A dropdown grows from its trigger, a panel enters from the side it was opened from and a tab indicator travels between the two tabs. Prefer `translateY(100%)` over a pixel offset where the element should travel its own height.

## A press changes the fill

A pressed control takes its pressed fill over `100ms` and keeps its size; a disabled one doesn't react. Where the project's own system shrinks a pressed button, keep its value and give the button an opt-out where the motion would distract, through the component's existing variant API or a `static` prop. Recipes for the fill, and for a project that shrinks: [transitions.md](reference/transitions.md#a-pressed-fill).

## Stagger only an entrance that was asked for

Content is there when the page is. Where the brief or the design system asks for a staged entrance, stagger semantic chunks `30ms` to `80ms` apart, as [enter-exit.md](reference/enter-exit.md) shows, and never block interaction while it plays. Where several elements move on one event, give each a role and animate one entrance per container; see [choreography.md](reference/choreography.md).

## Exits are shorter and smaller than enters

Anything in the base's table closes as its row says; a row with one time uses it both ways. Anything else exits with opacity, `4px` of blur and a fixed `-12px` `translateY` over `150ms` with `ease-out`, never the full container height. Slide fully out only where the destination carries meaning, such as a drawer closing. Remove the element instantly where motion adds no information. See [enter-exit.md](reference/enter-exit.md#exit-animations).

## Skip state animations on first render

Set `initial={false}` on an `AnimatePresence` that wraps a state swap, so the default state does not animate in on mount. Never set it around an intentional entrance such as a staggered hero. See [transitions.md](reference/transitions.md#skip-animation-on-page-load). A swapped result set, rows a virtual list mounts and a reset also snap: [transitions.md](reference/transitions.md#changes-nobody-caused-snap).

## Cross-fade contextual icons with exact values

Where an icon swaps on an infrequent state change, such as play to pause or copy to copied, cross-fade it. Scale runs `0.9` to `1`, opacity `0` to `1` and blur `4px` to `0px`, with the base's time and curve.

A tab's icon swap and the actions a row reveals on hover fall under **How often it is seen decides whether it moves**. The recipes, with and without a motion library, are in [icon-transitions.md](reference/icon-transitions.md). A number or word changing in place: [transitions.md](reference/transitions.md#changing-numbers-and-words).

## One layoutId per shared element

Motion animates between two elements that share a `layoutId`, even when they render in different places with different sizes. Give each pair its own id. Unrelated elements that share one, such as list rows or two tab groups, animate into each other.

The two may be mounted together. Where the origin stays on the page, as a card does behind its dialog, Motion cross-fades them. Wrap the new element in `AnimatePresence` so it animates back to the origin on close.

Leave `initial` and `exit` off an element with a `layoutId`, because they run during the move. Pass a value that differs between the two states, such as `borderRadius`, through `animate` and never a class. See [layout-animation.md](reference/layout-animation.md).

## Choose the AnimatePresence mode by where the children sit

| Mode | Use |
| --- | --- |
| `sync`, the default | The children occupy different places and can animate at once |
| `wait` | The new child may enter only after the old one has left |
| `popLayout` | The children cross-fade in the same place |

A child that swaps for another carries a `key` that changes with the state, because the key change is what runs the exit and the enter. A single child that mounts and unmounts needs none. See [layout-animation.md](reference/layout-animation.md#presence-modes).

## Measure the content to animate height

A container whose content changes stays at `height: auto` on both sides, so it snaps to the new size. Measure an inner wrapper with a `ResizeObserver` and animate the outer element to that number.

The measuring `ref` goes on the inner wrapper, never on the element whose height animates. The measurement is `0` until the content mounts, so give the first state a fixed height. Skip the animation where the content changes on every keystroke, such as a results list. See [layout-animation.md](reference/layout-animation.md#animated-height).

## A drag ends where you decide

A row that snaps open and closed sets `dragMomentum={false}`, so it lands on a snap point and never where velocity throws it. Set `dragConstraints` to the outermost snap points and `dragElastic` to `0.05`. On release, animate to the nearest snap point with a spring. The commit threshold is half the distance to that point. See [drag.md](reference/drag.md).

A dismissal that is not a snap, such as a toast or a drawer, commits on velocity as well as distance. Past an edge the element slows with friction and never hits a wall, a drag captures the pointer, and a second finger is ignored once a drag has begun. The recipes are in [drag.md](reference/drag.md#gesture-physics).

Prefer Motion's gesture props over hand-wired pointer events. `whileTap` also fires on the Enter key, and `whileHover` ignores touch. The table is in [drag.md](reference/drag.md#gesture-props). While the finger is down the element tracks it 1:1, with no spring or transition; on release a spring seeded with the gesture's velocity finishes it. Sheets, linked values, holds and the touch checklist are in [gestures.md](reference/gestures.md).

## Reveal with clip-path

`clip-path: inset()` reveals, wipes and fills without moving the element, so it needs no layout and no extra DOM. It carries a tab bar's color change, a hold-to-confirm fill, an image reveal on scroll and a comparison slider. The recipes are in [clip-path.md](reference/clip-path.md).

## Gate motion behind the reduced-motion preference

`accessibility-review` owns the requirement. Where a recipe in the reference files shows only the full-motion form, add this gate when you use it. Run movement, blur and entrance or exit scale only under `prefers-reduced-motion: no-preference`. Under reduced motion, replace them with an opacity cross-fade rather than removing the element instantly: reduced motion means gentler, never zero.

A global reduced-motion reset in the project's stylesheet counts as the gate for CSS transitions and animations only when it leaves opacity running. One that zeroes every duration, such as `transition-duration: .01ms !important`, kills the cross-fade, so replace it with a gate on the transform and blur parts alone. No stylesheet reset reaches a Motion component, which needs `MotionConfig` or `useReducedMotion()`.

A loading spinner keeps turning, because it is often the only sign of work. A design system's written decision for a motionless spinner wins where something else on screen still says work is going on, such as a "Saving…" label or a moving count.

`MotionConfig reducedMotion="user"` disables every Motion transform animation, the press scale included, and keeps opacity and color, so a Motion press gets an opacity or color change as its gentler feedback. Recipes for CSS, Tailwind and Motion are in [transitions.md](reference/transitions.md#reduced-motion-fallback).

## Suppress transitions on theme switch

Disable every transition for the theme swap, force a style flush and restore transitions after the next frame. Otherwise every color transition fires at once and the switch smears. See the [recipe](reference/transitions.md#suppress-transitions-on-theme-switch).

## Transition only what changes

Name the exact properties, as in `transition-property: scale, opacity`, and never `all`. Keep `outline` and a `box-shadow` focus ring out of every such list, or the ring lags a fast Tab. Animate `transform`, `opacity`, `filter` and `clip-path`, which skip layout. Measured height is the one layout property worth animating. Set a transform directly on the element and never through a CSS variable on a parent, which recalculates every child. See [performance.md](reference/performance.md).

## will-change fixes a jump you have seen

Add `will-change` only after you see the first frame stutter, or the element shift by `1px`–`2px` as its animation starts or settles. That shift shows most in Safari on iOS. Name the property you animate: `scale` for `scale`, `transform` for `transform`. Limit it to transform properties, `opacity` and `filter`, and never use `all`. It makes the element a containing block for fixed descendants. See [performance.md](reference/performance.md#use-will-change-sparingly).

## Load only the Motion features in use

Where the project wraps the app in `LazyMotion`, use the `m` components from `motion/react-m` and check which feature set it loads. Shared layout animation and drag need `domMax`, and do nothing under `domAnimation`. The feature sets are in [performance.md](reference/performance.md#lazy-motion).

## Slow it down before you call it done

Speed hides flaws. Replay every animation you built or changed at a tenth of its speed and step through it, then fix what shows and check again at full speed. The flaws to look for and the ways to slow each kind of animation are in [slow-motion.md](reference/slow-motion.md). Test a drag or swipe on a real device.

## Before you finish

| Detection | Fix |
| --- | --- |
| `transition-all` or `transition: all` | Name the changing properties |
| `animation:` set on `:hover`, `.open` or another toggled class | A transition on the same properties |
| `ease-in` on a UI element | `ease-out`, or `--ease-move` for on-screen movement |
| A duration that differs from the base's row, in a project with no consistent value of its own | The base's time and curve |
| An `:active` or `whileTap` scale in a project whose system doesn't set one | A fill change over `100ms` |
| `:active` scale with no `:disabled` exclusion | `:not(:disabled):active`, or `enabled:active:` on an element that is never a link |
| An animation on a keyboard action, or on a menu opened all day | Remove it |
| A `bounce` above `0.3`, or above `0` with no flick or playful surface, or a spring on anything but a drag or a playful surface | `bounce: 0` on a drag release; elsewhere a tween with the curve above |
| A spring on a transition that changes only color or opacity | `ease-out` with a duration |
| `scale(0)`, or an enter from a `scale` below `0.9` | `0.95`–`0.97` with `opacity: 0` |
| A modal or panel entering from a `scale` below `0.97` | `0.97` |
| A popup anchored to a trigger with no `transform-origin`, or `origin-center` | The library's origin variable |
| An exit as long as its enter, unless the base's row has one time | The base's closing time, and `12px` where it travels |
| A stagger the brief or the design system doesn't ask for | Everything arrives at once |
| A stagger it does ask for, over `80ms` between product-UI items | `30ms`–`80ms` |
| `opacity: 0` in a base rule that only an `animation` reveals | Hidden state in the `from` keyframe, `animation-fill-mode: both` |
| `translate`, `filter`, `motion.*`, `m.*` or an entrance or exit `scale` with no `prefers-reduced-motion`, `motion-safe:`, `MotionConfig` or global guard | Gate it and cross-fade opacity under reduced motion |
| A `motion.*` or `m.*` element whose only guard is a stylesheet reset | `MotionConfig reducedMotion="user"` |
| `filter` animated by Motion with `MotionConfig reducedMotion` as its only guard | Branch on `useReducedMotion()` |
| Color transitions plus a theme toggle with no `disableTransitionOnChange` or override | The theme-switch suppression recipe |
| `will-change: all`, or `will-change` on an element that never animates | Name the animated property or delete it |
| `setProperty('--x', …)` on a parent to drive a child's transform | Set `transform` on the element |
| One `layoutId` on unrelated elements, such as list rows or two tab groups | An id for each pair, built from the item's key |
| `initial` or `exit` props on a `layoutId` element | Remove them, and keep `AnimatePresence` only where the origin stays mounted |
| A child of `AnimatePresence` that swaps for another with no `key` | Key it by the state |
| `height: "auto"` animated on a container whose children swap | The measured height |
| A measuring `ref` on the element whose height animates | An inner wrapper |
| A snapping drag with `dragMomentum` left on | `dragMomentum={false}` |
| A dismiss that needs a distance threshold alone | Add the velocity test |
| `layoutId` or `drag` under `LazyMotion features={domAnimation}` | `domMax` |

## Reporting

**Verification.** Without a browser, read every animated state from the code with its properties, durations, easings and origin. With one, walk each state, reverse it mid-flight and replay it slowed as [slow-motion.md](reference/slow-motion.md) describes. Report every check you could not run as `Not verified`.

A standalone review takes its severity ladder and format from [reporting.md](reference/reporting.md), which is the Before / After / Why table.
