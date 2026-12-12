---
name: ui-motion-recipes
description: Copy-ready recipes for 14 common UI animations - button press, tab indicator, number counter, expanding cards, magnetic buttons, mouse spotlight, icon morphing, expanding buttons, slide direction, animated sorting, drag and drop, interruptible animations, animated undo, plus kawaii text. Use when the user asks to add, fix, or polish one of these specific effects, or says "animate these". Gives the technique, working code, timing, reduced-motion and interruption rules for each. Defers motion philosophy to Emil Kowalski's skills (animate, choreograph, gestures, interrupt-ui).
---

# UI Motion Recipes

A catalog, not a philosophy. Each recipe: technique, code, values, and the trap. The judgment about *whether* and *how much* to animate lives in the sibling skills; load them, don't restate them:

| Need | Skill (read `../<name>/SKILL.md` if you cannot invoke it by name) |
| --- | --- |
| Should this animate at all, which curve, which tool | `animate` (its Step 1 frequency gate wins over every recipe here) |
| Several elements moving together | `choreograph` |
| Drag, swipe, sheets, springs with velocity | `gestures`, `apple-design` |
| Anything that jumps when triggered twice | `interrupt-ui` |
| Frame drops | `animation-performance` |
| Audit the result | `review-animations` |

## Shared tokens

Reuse the project's tokens if they exist. Otherwise define these once, never inline new curves:

```css
:root {
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);
  --ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);
  --ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
  --dur-press: 160ms; --dur-ui: 200ms; --dur-move: 250ms; --dur-count: 900ms;
}
@media (prefers-reduced-motion: reduce) {
  /* keep opacity/color feedback, drop movement */
  *, ::before, ::after { transition-duration: 0.01ms !important; animation-duration: 0.01ms !important; }
}
```

Rules for every recipe:

- Animate `transform`, `opacity` (and `clip-path`). Never `transition: all`. Never `scale(0)`; start at 0.9-0.97.
- Hover effects sit behind `@media (hover: hover) and (pointer: fine)`.
- State toggles use transitions, not keyframes: transitions retarget from the current value when interrupted.
- Keyboard focus gets the same feedback as hover. Reduced motion removes movement, not feedback.
- Frequent surfaces (lists navigated by keyboard, command menus, table rows) get no motion.

---

## 01 Button press

```css
.btn { transition: transform var(--dur-press) var(--ease-out); }
.btn:active { transform: scale(0.97); }
```

`scale` carries the label and icon, so it reads as a physical press. `:active` needs no hover gate. Trap: `scale(0.9)` looks broken; stay within 0.95-0.98. Full version: `animate/RECIPES.md` "Button press".

## 02 Tab indicator

Two options:

1. **Color-synced (preferred):** duplicate the tab list, style the copy as "active", clip it. Text and pill change together because one element is revealed, not two colors interpolated.

```css
.tabs-active-copy { clip-path: inset(0 var(--r) 0 var(--l) round 999px); transition: clip-path var(--dur-move) var(--ease-in-out); }
```
```js
// on select: measure the tab, write the insets
const t = tab.getBoundingClientRect(), p = list.getBoundingClientRect();
copy.style.setProperty('--l', `${t.left - p.left}px`);
copy.style.setProperty('--r', `${p.right - t.right}px`);
```

2. **Plain sliding pill (React):** Motion `layoutId` on the indicator, rendered only inside the active tab. Motion corrects scale distortion, so the pill keeps its radius.

```jsx
{active && <motion.span layoutId="tab-pill" className="pill" transition={{ type: 'spring', duration: 0.3, bounce: 0 }} />}
```

Trap: animating `left`/`width` of the pill. Recompute rects on resize and font load.

## 03 Number counter

Pure CSS, no JS ticking, interruptible because it is a transition on a registered property:

```css
@property --n { syntax: "<integer>"; initial-value: 0; inherits: false; }
.count { --n: 0; counter-reset: n var(--n); transition: --n var(--dur-count) var(--ease-out); font-variant-numeric: tabular-nums; }
.count::after { content: counter(n); }
.count.in-view { --n: var(--to); }   /* set style="--to:1284" and add .in-view with IntersectionObserver */
```

Rules: `tabular-nums` always (width must not jitter). Run once, on first view. Put the final value in text content or `aria-label` so screen readers and no-JS get the real number. Reduced motion: render the final value. Never count up data a user is acting on (balances, prices in a cart). Other tools: Motion `useSpring` + `useTransform` for formatted or decimal values; digit-column "odometer" (`translateY` of stacked digits) for a rolling look.

## 04 Expanding cards

- **In place** (accordion-like): grid track, no height math.

```css
.card-body { display: grid; grid-template-rows: 0fr; transition: grid-template-rows var(--dur-move) var(--ease-in-out); }
.card[data-open] .card-body { grid-template-rows: 1fr; }
.card-body > div { overflow: hidden; min-height: 0; }
.card-body > div > * { opacity: 0; transition: opacity var(--dur-ui) var(--ease-out); }
.card[data-open] .card-body > div > * { opacity: 1; transition-delay: 60ms; }
```

- **Card to detail view** (shared element): View Transitions or Motion layout.

```js
card.style.viewTransitionName = 'hero';          // only one element may own a name at a time
document.startViewTransition(() => openDetail());
```
```jsx
<motion.div layoutId={`card-${id}`} />  {/* + layout="position" on text children to stop text stretching */}
```

Trap: animating `width`/`height` directly on a card that holds an image or text (they reflow every frame). `aria-expanded` on the trigger. Duration 250-350 ms; faster for small cards.

## 05 Magnetic buttons

Marketing CTAs only (never dense UI, never touch).

```css
.magnet { transition: transform 500ms var(--ease-out); }
.magnet[data-active] { transition: none; }       /* follow the pointer 1:1, spring back on leave */
```
```js
if (matchMedia('(hover:hover) and (pointer:fine)').matches && !matchMedia('(prefers-reduced-motion:reduce)').matches) {
  let r;
  el.addEventListener('pointerenter', () => { r = el.getBoundingClientRect(); el.dataset.active = ''; });
  el.addEventListener('pointermove', (e) => {
    const x = (e.clientX - r.left - r.width / 2) * 0.3, y = (e.clientY - r.top - r.height / 2) * 0.3;
    const c = (v) => Math.max(-10, Math.min(10, v));
    el.style.transform = `translate(${c(x)}px, ${c(y)}px)`;
  });
  el.addEventListener('pointerleave', () => { delete el.dataset.active; el.style.transform = ''; });
}
```

Values: strength 0.2-0.35, clamp 8-12 px. Cache the rect on enter (not per move). Write `transform` on the button itself, not a CSS variable on a parent. Focus-visible gets a normal ring, no movement. Optionally move the label at half strength for depth.

## 06 Mouse spotlight

```css
.spot { position: relative; isolation: isolate; }
.spot::before {
  content: ""; position: absolute; inset: 0; z-index: -1; border-radius: inherit; opacity: 0;
  background: radial-gradient(260px circle at var(--mx, 50%) var(--my, 50%), rgb(255 255 255 / 0.09), transparent 65%);
  transition: opacity var(--dur-move) var(--ease-out);
}
@media (hover: hover) and (pointer: fine) { .spot:hover::before { opacity: 1; } }
```
```js
let raf = 0;
card.addEventListener('pointermove', (e) => {
  if (raf) return;
  raf = requestAnimationFrame(() => {
    const b = card.getBoundingClientRect();
    card.style.setProperty('--mx', `${e.clientX - b.left}px`);
    card.style.setProperty('--my', `${e.clientY - b.top}px`);
    raf = 0;
  });
});
```

Gradient repaints, so keep it to a handful of cards; do not apply it to a long list. Border-glow variant: put the gradient on a pseudo with `padding: 1px` and a `mask` that cuts out the content box. Decorative: it must not carry meaning and must be invisible without hover.

## 07 Icon morphing

- **Different icons** (copy to check, menu to close, play to pause): stack both, crossfade with scale and a touch of blur.

```css
.swap > svg { position: absolute; inset: 0; transition: opacity var(--dur-ui) var(--ease-out), transform var(--dur-ui) var(--ease-out), filter var(--dur-ui) var(--ease-out); }
.swap > .off { opacity: 0; transform: scale(0.25); filter: blur(4px); }
```

- **Same structure** (hamburger lines to X): transform the strokes (`translateY` then `rotate`), or interpolate SVG `d` only when both paths have identical command sequences (Motion `animate` on `d`, or flubber).

Duration 200 ms. Both icons stay in the DOM, with `aria-hidden` on both and the state conveyed by the button's `aria-label` / `aria-pressed`. Trap: animating between two unrelated path strings (it twists). Success confirmations (copy, save) revert after about 1.5 s.

## 08 Expanding buttons

Icon button that reveals its label or an input (search, add, FAB to pill).

```css
.xbtn { display: inline-grid; grid-template-columns: auto 0fr; align-items: center; transition: grid-template-columns var(--dur-move) var(--ease-in-out); }
.xbtn:is(:hover, :focus-visible, [data-open]) { grid-template-columns: auto 1fr; }
.xbtn .label { overflow: hidden; min-width: 0; white-space: nowrap; opacity: 0; transition: opacity var(--dur-ui) var(--ease-out); }
.xbtn:is(:hover, :focus-visible, [data-open]) .label { opacity: 1; transition-delay: 60ms; }
```

This is layout-affecting, so use it on one or two buttons, never in repeated lists. For a pill that grows from a circle, use Motion `layout` and keep `borderRadius` as a style prop so it is corrected. The label must be readable by assistive tech when collapsed (`aria-label` on the button). Gate the hover trigger; touch opens with tap (`data-open`).

## 09 Slide direction

Direction follows navigation: forward enters from the right, back from the left; up/down likewise.

```jsx
const [[page, dir], setPage] = useState([0, 0]);
const go = (n) => setPage([n, Math.sign(n - page)]);

const v = {
  enter: (d) => ({ x: d * 24, opacity: 0 }),
  center: { x: 0, opacity: 1 },
  exit: (d) => ({ x: d * -24, opacity: 0 }),
};
<AnimatePresence mode="popLayout" custom={dir} initial={false}>
  <motion.div key={page} custom={dir} variants={v} initial="enter" animate="center" exit="exit"
              transition={{ duration: 0.25, ease: [0.23, 1, 0.32, 1] }} />
</AnimatePresence>
```

Distance: 16-32 px for content swaps inside a container; full width only for page-level navigation. Reduced motion: opacity only (set x to 0). Wizards: pass the direction explicitly, do not infer it from index when steps can be skipped. CSS-only: set `data-dir="forward|back"` on the container before the swap and key two `@keyframes` off it.

## 10 Animated sorting

FLIP: measure First, apply the change, measure Last, Invert with a transform, Play to identity.

```js
function flip(container, mutate) {
  const items = [...container.children];
  const first = new Map(items.map((el) => [el, el.getBoundingClientRect()]));
  mutate();                                              // reorder DOM / change sort key
  for (const el of container.children) {
    const a = first.get(el), b = el.getBoundingClientRect();
    if (!a) continue;
    const dx = a.left - b.left, dy = a.top - b.top;
    if (!dx && !dy) continue;
    el.getAnimations().forEach((x) => x.cancel());       // restart from the new position, no double animation
    el.animate([{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'none' }],
               { duration: 280, easing: 'cubic-bezier(0.77, 0, 0.175, 1)' });
  }
}
```

React: Motion `layout` on each item with `key={item.id}` (never the index), or `Reorder.Group` for user-driven order. Browser-native: `view-transition-name: item-${id}` plus `document.startViewTransition`. No stagger on sort (it makes the list feel slow); items that leave fade, items that arrive fade in at their slot. Keep the sort control itself instant.

## 11 Drag and drop

Read `gestures` before building. Non-negotiables:

- Pointer events with `setPointerCapture`; `touch-action: none` on the handle only. The item tracks the pointer 1:1, no easing while held.
- Lift on grab: `scale(1.03)` plus a larger shadow, 150 ms. Leave a placeholder gap (or collapse it) so siblings animate with FLIP (recipe 10).
- Drop settles with a spring from the release velocity into the slot (Motion `drag` + `dragSnapToOrigin` / `Reorder`, or dnd-kit `DragOverlay`).
- Cancel on `Escape` and on `pointercancel`; return to origin.
- Keyboard path is required: dnd-kit `KeyboardSensor`, or "Move up / Move down" buttons, with live-region announcements.
- Libraries over hand-rolling: dnd-kit for lists/boards, Motion `Reorder` for a single axis. See `pick-ui-library`.

## 12 Interruptible animations

Read `interrupt-ui` and run its audit. The test for every recipe above: trigger it, then reverse it at 50% progress, then trigger it three times fast. Nothing may jump, restart from zero, ignore the click, or block the page.

- State toggles: CSS transitions (they retarget from the current computed value). Keyframes restart from 0; avoid them for toggles.
- WAAPI: to reverse, `anim.reverse()`, or `getComputedStyle` the current value, `cancel()`, start the new animation from that value. Never wait for `finished` before accepting input.
- Springs (Motion, `apple-design`): inherit velocity on retarget; this is the preferred mechanism for anything gesture-driven.
- Exit animations: if the item is re-added mid-exit, it must reverse, not remount.
- Never `pointer-events: none` for the duration of an animation.

## 13 Animated undo

Soft-delete first, hard-delete later. The undo is the same transition played in reverse, so it is interruptible by construction.

```css
.row { display: grid; grid-template-rows: 1fr; transition: grid-template-rows var(--dur-move) var(--ease-in-out), opacity var(--dur-ui) var(--ease-out), transform var(--dur-ui) var(--ease-out); }
.row > div { overflow: hidden; min-height: 0; }
.row[data-removed] { grid-template-rows: 0fr; opacity: 0; transform: scale(0.98); }
```
```js
function remove(row) {
  row.dataset.removed = '';
  const t = toast('Item deleted', { action: { label: 'Undo', onClick: () => { delete row.dataset.removed; clearTimeout(timer); } }, duration: 6000 });
  const timer = setTimeout(() => commitDelete(row.id), 6000);   // server delete only after the window closes
}
```

Rules: the undo toast lives 5-8 s and also answers `Cmd/Ctrl+Z`. The restored row returns to its original index (do not append). Announce both actions in an `aria-live="polite"` region. Reduced motion: instant swap, the toast stays. Use Sonner for the toast (`pick-ui-library`). If the delete can fail server-side, restore the row and say so.

## 14 Kawaii text

Playful headings, loaders, empty states. Not for body text, not on frequent surfaces. Letters bounce in a wave and squish on landing.

```html
<h2 class="kawaii" aria-label="Hello friend"><span aria-hidden="true">
  <span style="--i:0">H</span><span style="--i:1">e</span><span style="--i:2">l</span><span style="--i:3">l</span><span style="--i:4">o</span>
</span></h2>
```
```css
.kawaii { font-family: "Fredoka", "Baloo 2", "Nunito", ui-rounded, system-ui, sans-serif; font-weight: 600;
          color: #ff6fb1; text-shadow: 0 2px 0 #fff, 0 4px 0 #ffd1e8; }
.kawaii span span { display: inline-block; transform-origin: 50% 100%; }
@media (prefers-reduced-motion: no-preference) {
  .kawaii span span { animation: hop 1400ms var(--ease-out) infinite; animation-delay: calc(var(--i) * 70ms); }
}
@keyframes hop {
  0%, 60%, 100% { transform: translateY(0) scale(1, 1); }
  20%           { transform: translateY(-0.28em) scale(0.94, 1.08); }   /* stretch going up */
  40%           { transform: translateY(0) scale(1.1, 0.88); }          /* squish on landing */
  50%           { transform: translateY(0) scale(0.98, 1.02); }
}
```

Rules: split into spans in JS or at build time (`text.split('')`, keep spaces as `&nbsp;`), set `aria-label` on the heading and `aria-hidden` on the split copy. Rounded font, 2-3 pastel colors, soft hard-edged shadow. Run once on enter or on hover for headings; loop only in a loader. Limit to about 20 letters (each letter is an animation). Reduced motion: static text.

---

## Delivery checklist

0. Inspired by a named source? Rebuild the pattern; see `design-suite/references/inspiration.md`.
1. Passed the `animate` frequency and purpose gate.
2. Uses shared tokens, no new curves, no `transition: all`.
3. Reduced motion, hover gating, and keyboard parity shipped with it.
4. Interrupted at 50% and triggered 3x fast without a jump.
5. `animation-performance` check if it runs on scroll or pointermove.
6. Run `review-animations` on the diff.
