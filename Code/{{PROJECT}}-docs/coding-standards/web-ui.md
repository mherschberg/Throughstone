# Web UI standards — {{PROJECT}}

> **Starting point — review and customize.** These are sane defaults so every screen is built the
> same way from day one. Change anything that doesn't fit your team.
>
> **Cross-cutting: markup, styling, and accessibility for any UI a browser engine renders** — a
> web app or site, a desktop app built on Electron or Tauri, or a webview inside a native app —
> whatever framework or language builds it. Component code follows its language's standard
> ([`typescript.md`](typescript.md) for TypeScript and JavaScript, including how React components
> are named); this file covers the HTML it renders and the CSS that styles it. The UI / Design
> System architecture doc decides the design tokens, the component library, the CSS approach, and
> the accessibility target; this file pins how markup and styles are written against them. Native
> screens (SwiftUI, Jetpack Compose, Flutter) follow their language's standard and their
> platform's own accessibility guide, not this file. Record real decisions (the CSS approach, the
> browsers you support) in an ADR and link it from this file.

**Baseline:** [WCAG 2.2](https://www.w3.org/TR/WCAG22/) at Level AA, read with its
[Understanding](https://www.w3.org/WAI/WCAG22/Understanding/) pages; the W3C's
[Using ARIA](https://www.w3.org/TR/using-aria/) and the
[ARIA Authoring Practices Guide](https://www.w3.org/WAI/ARIA/apg/) (APG) for custom widgets;
[MDN](https://developer.mozilla.org/) for HTML and CSS; and web.dev's
[Core Web Vitals](https://web.dev/articles/vitals) for performance. Lint styles with
**[Stylelint](https://stylelint.io/)**, lint JSX with
**[eslint-plugin-jsx-a11y-x](https://github.com/eslint-community/eslint-plugin-jsx-a11y-x)** where
React is used, and test with **[axe-core](https://github.com/dequelabs/axe-core)**. Pin them in CI
so the standard is enforced, not just documented.

## Accessibility target
- **WCAG 2.2 Level AA**, unless the UI / Design System architecture doc records another target.
  WCAG 2.2 keeps every WCAG 2.1 success criterion except 4.1.1 Parsing, which it made obsolete,
  so content that meets 2.2 AA also meets 2.1 AA and 2.0 AA. A law or contract that names an
  earlier version may still ask you to report 4.1.1.
- **Accessible is part of done.** A screen isn't finished until it works with a keyboard alone,
  at 200% zoom, and with a screen reader (see Testing). Retrofitting it later means reworking
  every component.

## Semantic HTML
- **Use the element made for the job:** `<button>` for an action, `<a href>` for navigation,
  `<input>`, `<select>`, and `<textarea>` for input, `<table>` with `<th>` for tabular data,
  `<ul>`/`<ol>` for lists. Never a clickable `<div>` or `<span>`: it has no role, no keyboard
  access, and no focus, and every one of those has to be rebuilt by hand.
- **Landmarks:** one `<main>` per page, plus `<header>`, `<nav>`, `<footer>`, and `<aside>` where
  they apply. Give each landmark a distinct name when there's more than one of its kind
  (`<nav aria-label="Breadcrumb">`).
- **Headings outline the page:** one `<h1>`, and levels in order without skipping one on the
  way down. Choose the level by structure and set its size in CSS.
- Set `<html lang>`, and `lang` on any passage in another language, so screen readers pronounce it
  correctly.
- Every page has a unique, descriptive `<title>`. In a single-page app, update the title on each
  route change. Screen readers don't announce a title change, so also move focus to the new
  view's heading (give it `tabindex="-1"`) or announce the new page in a live region.

## ARIA
- **The first rule of ARIA:** if a native HTML element or attribute has the semantics and
  behaviour you need, use it rather than adding ARIA to another element. ARIA changes only what
  assistive technology is told; it adds no keyboard handling or behaviour.
- Don't change an element's native role (`<h2 role="tab">`); wrap it instead. Never put
  `role="presentation"` or `aria-hidden="true"` on an element that can take focus.
- **Building a custom widget** (combobox, tabs, menu, tree)? Follow its APG pattern for roles,
  states, and keyboard interaction, and keep the `aria-*` states (`aria-expanded`,
  `aria-selected`) in step with what's on screen. Prefer a tested component library's version
  to writing your own.
- Every interactive element has an accessible name — its visible text, a `<label>`, or, for an
  icon-only control, `aria-label` or visually hidden text.
- Announce status messages that appear without a focus change (a "Saved" notice, a result count)
  with a live region: `role="status"` for most, `role="alert"` only for urgent ones. The live
  region must be in the page before its text changes.

## Keyboard & focus
- **Everything works with a keyboard alone**, and focus never gets trapped where Tab or Escape
  can't leave.
- **Focus order follows the reading order.** Keep the DOM in visual order rather than rearranging
  with CSS, and never use a positive `tabindex`: `tabindex="0"` makes a custom control focusable,
  and `tabindex="-1"` lets script focus something that Tab skips.
- **Focus is always visible.** Never remove the outline without a replacement; style
  `:focus-visible`. A sticky header or footer must not cover the focused element — add
  `scroll-padding` to match its height.
- A skip link ("Skip to main content") is the first focusable element on pages with repeated
  navigation.
- **Dialogs:** prefer the native `<dialog>` opened with `showModal()`, which gives you most of
  this. Focus moves into the dialog when it opens, stays inside it, Escape closes it, and focus
  returns to the control that opened it, or to the next logical place if that control is gone.
- **Pointer targets** are at least 24 × 24 CSS pixels, or spaced so that a 24-pixel circle
  centred on each touches no other target and no other small target's circle. Links inside a
  sentence are exempt. Anything done by dragging also works with clicks or taps, without
  dragging.

## Forms
- **Every control has a visible `<label>`** tied to it with `for`/`id` (or by wrapping). A
  placeholder isn't a label: it disappears when the user types. The control's accessible name
  contains its visible label text, so speech users can say what they see.
- Group related controls, such as a set of radio buttons, in a `<fieldset>` with a `<legend>`.
- Mark required fields in the label text, not by colour or an unexplained asterisk alone, and use
  the `required` attribute.
- Use `autocomplete` with the right token (`email`, `given-name`, `current-password`) on fields
  that collect information about the user.
- **Errors:** say in text which field is wrong and how to fix it; tie the message to the field
  with `aria-describedby` and set `aria-invalid="true"`. On a failed submit, move focus to the
  first invalid field, or to an error summary at the top that links to each one.
- Validate on submit or when a field loses focus, and don't mark a field invalid while the user is
  still filling it in. Feedback while typing is fine where it helps, such as a password-strength
  hint, if a polite live region announces it.
- Don't ask for the same information twice in one process: fill it in or offer it to select,
  unless entering it again is needed for security.
- **Sign-in:** let users paste and let password managers fill fields, and don't make remembering,
  transcribing, or solving something the only way in. Recognising objects, or content the user
  supplied, is allowed at AA.

## Images & media
- **Every `<img>` has `alt`.** An informative image's text says what it conveys, not what it
  looks like; an image in a link or button describes the action; a decorative image gets
  `alt=""` so screen readers skip it. Describe a chart or diagram in nearby text or a linked
  description.
- An inline SVG icon beside visible text gets `aria-hidden="true"`; an icon-only control gets its
  name as under ARIA.
- Video has captions, audio-only content a transcript, and silent video a text or audio
  alternative. Prerecorded video whose visuals carry information has audio description. Sound
  that plays automatically for more than three seconds has a way to pause or stop it, or a
  volume control of its own.

## Colour, contrast & text
- **Contrast at least 4.5:1** for text, **3:1** for large text (18 pt, or 14 pt bold — about
  24 and 18.7 CSS px), and **3:1** for the parts of controls and graphics a user needs to see,
  including focus indicators. Check each token pair once in the design system, in every theme,
  rather than screen by screen.
- **Never colour alone** to carry meaning: links in body text are underlined, and errors and
  statuses carry text or an icon as well.
- **Text scales:** size text in `rem`, never disable or limit browser zoom (no
  `user-scalable=no`, and no `maximum-scale` below 5 in the viewport tag), and don't give text
  containers fixed heights. The page must work at 200% text size, at a 320-CSS-pixel-wide
  viewport without scrolling in two dimensions (maps and data tables excepted), and with the
  WCAG text-spacing overrides applied (line height 1.5, paragraph spacing 2×, letter spacing
  0.12×, word spacing 0.16× the font size).
- Content shown on hover or focus (a tooltip, a submenu) can be dismissed without moving the
  pointer or focus (Escape, by default), can be hovered without vanishing, and stays until the
  user moves away.

## Motion
- **Honour `prefers-reduced-motion`.** Put non-essential animation — parallax, large movements,
  zooms — inside `@media (prefers-reduced-motion: no-preference)`, or remove it under
  `reduce`. This goes past AA: WCAG puts animation triggered by interaction at AAA, but it can
  make some users ill.
- Anything that moves, blinks, or scrolls on its own for more than five seconds alongside other
  content can be paused, stopped, or hidden. Content that updates on its own alongside other
  content can be paused, stopped, or hidden, or its update rate changed, however briefly it runs.
- Nothing flashes more than three times a second.

## Responsive layout
- Include `<meta name="viewport" content="width=device-width, initial-scale=1">`.
- **Mobile first:** base styles for the narrowest screen, with `min-width` media queries adding
  to them at the breakpoints the UI / Design System doc defines. Use a container query where a
  component's layout depends on the space it's given rather than on the viewport.
- Lay out with flexbox and grid and relative units; avoid fixed widths, and give images
  `max-width: 100%`. Don't lock the page to one orientation.
- Use logical properties (`margin-inline-start`, not `margin-left`) so a right-to-left language
  works if the UI / Design System doc decides to support one.

## Design tokens & custom properties
- **Every colour, font, size, space, radius, shadow, z-index, and duration comes from a design
  token**, defined as CSS custom properties per the UI / Design System doc. No raw hex values or
  magic numbers in component styles.
- **Two tiers:** primitive tokens name values (`--color-blue-600`); semantic tokens name purposes
  (`--color-text-danger`) and point at primitives. Components use only semantic tokens, and a
  theme, such as dark mode, redefines the semantic ones. Set `color-scheme` so built-in controls
  and scrollbars match the theme.
- Pass dynamic values to CSS through a custom property (`style="--progress: 40%"`) rather than
  writing styles inline.

## CSS naming & scoping
- **The CSS approach is the UI / Design System doc's choice;** these rules hold whichever it is:
  - **Plain CSS:** kebab-case class names by default (stylelint-config-standard's
    `selector-class-pattern`). If you want block, element, and modifier visible in the name, use
    BEM's two-dashes style (`card__title--active`) and replace `selector-class-pattern` with a
    BEM pattern, since the default rejects `__` and `--`.
  - **CSS Modules:** class names are local to the file by default, so name them for their role in
    the component (`title`, not `cardTitle`), and keep global styles in one place. Multi-word
    names are camelCase, as CSS Modules recommends (`styles.sectionHeader`); set Stylelint's
    `selector-class-pattern` to camelCase for module files.
  - **Tailwind:** use utilities in markup and take every value from the theme rather than
    arbitrary values; an arbitrary value built only from theme variables (a `calc()`) is fine.
    When a combination repeats, extract a component or template partial; keep a custom class
    (built on theme variables or `@apply`) for a single element where a partial would be
    heavy-handed.
- **Style with classes**, not IDs or long element chains. Keep specificity low and flat: nest at
  most three levels, and use `:where()` for base styles that anything may override. Order whole
  layers of CSS (reset, base, components, utilities) with `@layer` rather than with specificity.
- **No `!important`** except in a utility class meant to always win, or to override a third
  party's inline styles — with a comment saying which. Note that `!important` in an earlier
  `@layer` beats one in a later layer. To override a third party's stylesheet, import it into
  your first layer instead.
- Hide content visually but keep it for screen readers with a shared visually-hidden class, never
  with `display: none`, which hides it from both.

## Documentation
- The project's docstring rule (see [`README.md`](README.md)) applies to component code in its
  language. In CSS, comment the *why* of anything non-obvious: a magic number, a z-index, a
  workaround for one browser, and each `!important`.

## Performance
- **Meet the Core Web Vitals** at the 75th percentile of page loads, on mobile and desktop
  separately: Largest Contentful Paint (LCP) **≤ 2.5 s**, Interaction to Next Paint (INP)
  **≤ 200 ms**, Cumulative Layout Shift (CLS) **≤ 0.1**. Measure them from real users (the
  `web-vitals` library, or the Chrome UX Report). Lab tools like Lighthouse help find causes, but
  a page-load test has no user input, so it reports Total Blocking Time in place of INP. Budgets
  beyond these come from the Scaling & Performance architecture doc.
- **Images:** give every image `width` and `height` (or an `aspect-ratio`) so nothing shifts when
  it loads; serve sizes that fit with `srcset` and `sizes`, in AVIF or WebP with a `<picture>`
  fallback. Add
  `loading="lazy"` to images below the fold, never to the LCP image, which gets
  `fetchpriority="high"`.
- Reserve space for content that arrives late (embeds, banners), and animate `transform` and
  `opacity` rather than properties that change layout.
- Load fonts as WOFF2 with `font-display: swap` (or `optional`), and preload only the ones the
  first screen needs (a font preload needs the `crossorigin` attribute).
- Don't block parsing: scripts in `<head>` are `defer`, `async`, or modules (which defer by
  default). Keep main-thread tasks short — break up long ones — so input gets a quick response.

## Linting
- **Stylelint** with `stylelint-config-standard` (or `stylelint-config-standard-scss` for Sass),
  plus `declaration-no-important`, `selector-max-id: 0`, and `max-nesting-depth: 3`. With
  Tailwind, let its at-rules (`@theme`, `@apply`, `@utility`, `@custom-variant`, `@source`)
  through `at-rule-no-unknown`'s `ignoreAtRules`. Let Prettier format CSS and HTML.
- **JSX:** eslint-plugin-jsx-a11y-x's `recommended` config (`jsxA11yX.configs.recommended`). It is
  the ESLint community's fork of eslint-plugin-jsx-a11y, which doesn't support ESLint 10, the only
  release line ESLint still supports. For other frameworks, use their equivalent —
  eslint-plugin-vuejs-accessibility for Vue, angular-eslint's `templateAccessibility` config for
  Angular — and don't ignore Svelte's built-in accessibility warnings.

## Testing
- **Automated accessibility checks:** run axe-core in component tests and in end-to-end tests
  (`@axe-core/playwright`, or the equivalent for your runner) on every page and every state —
  dialog open, error shown, menu expanded. Restrict the run to the WCAG A and AA tags
  (`wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`) — axe leaves its WCAG 2.2 rules off
  unless asked — and fail the build on any violation. Component tests in jsdom can't check
  contrast; the end-to-end run in a real browser covers it. Review axe's *incomplete* results by
  hand: those are checks it couldn't decide.
- **Automated tools find only part of the problems** — axe's authors put it at about 57% of WCAG
  issues. They can't judge whether alt text is meaningful, whether focus order makes sense, or
  whether a widget is usable, so **test every new flow by hand**:
  - **Keyboard:** Tab, Shift+Tab, Enter, Space, Escape, and arrow keys reach and operate
    everything, with focus visible throughout.
  - **Zoom and reflow:** 200% zoom, and a 320-pixel-wide viewport.
  - **Screen reader:** at least one pairing your users use — VoiceOver with Safari on macOS or
    iOS, NVDA with Firefox or Chrome on Windows, TalkBack with Chrome on Android.
  - **Preferences:** reduced motion and each theme.
- **Performance:** run Lighthouse CI on key pages as a lab check, and watch field data in
  production.
- Markup and CSS have no line coverage: the component language's coverage tool measures the
  logic, and every page and component state gets an automated accessibility check.
