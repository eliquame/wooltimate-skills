# 04 – Styling and CSS (measured)

Measured on Bricks 2.4.6, CSS loading "inline", Core Framework 2.1, Advanced Themer present (2026-12). Read
`bricks:bricks-design-systems`, `bricks:bricks-breakpoints` and `bricks:bricks-custom-code` first.

## Who can write what
- A builder-level (non-admin) user can write palettes and colours (incl. shades, dark mode, utility classes), global
  classes, theme styles (incl. conditions), the pseudo-class list, page elements, and preview a type scale.
- **Administrator only** (Bricks abilities): global variables and variable categories, global settings (incl.
  `cssLoading`), CSS file regeneration, enabling custom breakpoints. Reading the variable list works for builders even
  though the refusal hint says "change or read".
- **Token workaround without admin:** a palette colour with your own variable name (`raw:"--brand-primary"`) is printed
  as a real CSS variable in `:root` on every page (verified anonymously). Use `var(--x, fallback)` for non-colour
  tokens until an admin adds them.
- Breakpoints and Style Manager lists are full replacements of a site-wide list: do not change them on a shared site.

## Theme styles
- Section keys: `typography` (`typographyBody`, `typographyHeadings`, `typographyHeadingH1`…), `links` (`typography`,
  `typography:hover`), **`button`** (not `buttons`: `primaryBackground`, `primaryTypography`, `primaryBackground:hover`,
  `border`), `container` (`widthMax`), `general` (`containerMaxWidth`, `siteBackground`), `colors`, `section`,
  `divider`, `form`, element sections (`accordion.titleTypography`, `tabs.titleTypography`, `alert.infoBackground`),
  **`css`** (`stylesheet`). The `heading` section exists but has no `h2Typography` key.
- **Create does not validate section keys** (a typo is stored and silently ignored); update does and sometimes suggests
  the right key. Copy keys from an existing theme style rather than guessing.
- Reading a theme style without its id returns only label and conditions; pass the style id for settings.
- **A theme style without conditions applies nowhere.** `[{main:"ids", ids:[<page-id>]}]`; exclude with
  `exclude:true` (exclude wins); site-wide `{main:"any"}` (visible, global change). Scoping to one page is a safe
  "trial skin".
- **Scope of the container keys (source-checked, 2.4.6):** `typography.typographyHtml` = the HTML font size (default
  62.5 %; `100%` → 1rem = 16px; with the Style Manager "auto" HTML size regenerate the scales). `container.width` /
  `widthMin` / `widthMax` / `padding` act on **every** `.brxe-container` (nested ones too, plus
  `.woocommerce main.site-main`, `#brx-content.wordpress`). `general.containerMaxWidth` ("Root container width") and
  `general.sectionPadding` ("Root container padding") act only on `.brxe-container.root`.
- Check on the front end: the theme style is inline in `bricks-frontend-inline-css` (search e.g. `html {font-size:
  100%}`); with `cssLoading: file` regenerate the CSS files first.
- Output is inline and unlayered (`body{…} h1{…}`, links with a long `:where()` list, `.brxe-container{max-width}`).
- Partial theme styles (only some groups) trigger "Undefined array key" PHP warnings in REST / ability requests.

## Global classes
- Keys: `_prop`, `_prop:<breakpoint>` (`mobile_portrait`, `tablet_portrait`…), `_prop:<pseudo>` (`_typography:hover`).
  Only pseudo-classes on the site list are accepted (default `:hover :focus :active :before :after :hover:before
  :hover:after`); add `:focus-visible` etc. to the list first. `_outline` is not a class control; interactions cannot
  be stored on a class through the Abilities API.
- Sub-selectors: `selectors:[{selector:"&::before", settings:{…}}]`.
- **The compiled selector is qualified by element type:** `.btn.brxe-button` (specificity 0,2,0). A plain `.btn`
  override elsewhere loses.
- Only classes used on the page are printed; palette variables and colour utility classes are printed on every page
  (~300 B for a 6-colour palette with dark mode).
- **Removing a pseudo-class from the site list silently stops all CSS written for it** (settings remain, nothing
  renders). Only the ability warns; builder, import or restoring an old state do not.
- **`_cssCustom` is normalised on save:** `%root%` is rewritten to the real selector (`.my-class {…}` or
  `#brxe-<id> {…}`), and properties a control can express are lifted into controls (`margin:-1px` → `_margin`). Read-back
  CSS differs from what you sent; that is not an error.
- `#brxe-<id>` exists in the HTML only when the element has own styles ("element attributes as needed"). Interactions
  or CSS targeting `#brxe-<id>` of an unstyled element find nothing – give it a class or `_cssId`.
- Class versus per-element styling (measured): a 3-variant button class = 633 B CSS once; the same per element ≈ 600 B
  CSS **per instance**. Classes are cheaper from the second use.

## Ownership (compare-and-swap)
- One shared `version` counter for all design resources: a palette write invalidates the pseudo-class or class
  ownership you read before, even if that resource did not change. Re-read right before writing; chain writes of the
  same resource with the `ownership` returned by the previous response.
- Cheap ownership read: list with `perPage:1` and a page number past the end – returns only the ownership envelope.
- Colour shades: preview and save return different ids – use the save response.
- Palette colours: `light` is the required value; a colour `name` is not stored. A palette can be created with all its
  colours in one call.
- Type scale preview needs the full `scale` object (`scaleScope`, `scaleType:"tshirt"`, `scaleNames`, `prefix`,
  `minFontSize`, `minScaleRatio`, `maxFontSize`, `maxScaleRatio`, `baseline`); saving through the scale generator is
  disabled by Bricks.

## Breakpoint settings
- Desktop-first: the base breakpoint (`base:true`) is the widest, the others are `max-width`. Adding a custom
  breakpoint or changing a width needs no `allowRemovedBreakpoints`; deleting or renaming a key does.
- `set-breakpoints` also writes the switch (`customEnabled`) and needs the `globalSettingsOwnership` envelope from a
  fresh `list-breakpoints`. Administrator-only (agent roles are refused); as admin from the CLI:
  `wp eval-file … --user=<admin>` calling `wp_get_ability('bricks/set-breakpoints')->execute()` with the fresh envelopes.
- Only **CSS-generating** settings accept a `:breakpoint` suffix through the Abilities API; e.g. `slider-nested`
  `perPage:mobile_portrait` is rejected although the builder stores it.

## Cascade layers
- Only Bricks' own frontend CSS is layered (layers `bricks.reset`, `bricks.gutenberg`, `bricks.icons`). Theme styles,
  classes, palette and element CSS are unlayered, so they beat Bricks defaults regardless of specificity – but not
  third-party unlayered CSS (add-on stylesheets), where specificity and order decide.

## Core Framework with Bricks
- CF registers its variables as Bricks global variables (category "Core Framework"), its colours as a separate palette,
  and its classes as **locked** Bricks global classes with empty settings (CSS comes from the CF stylesheet).
- Class id = `<name>_c` (`padding-xl` → `padding-xl_c`); breakpoint suffixes collapse their double hyphen:
  `columns-2--on-m` → `columns-2-on-m_c`. HTML import binds by name; element trees need the id.
- Locked CF classes can be **applied**, not edited.
- A non-existent class id in `_cssGlobalClasses` is accepted silently and simply does nothing – resolve names to ids
  first.
- CF colour utilities (`text-primary_c`, `bg-primary_c`) assume a light theme; in dark sections contrast breaks.
- `brxc_*` grid utilities (e.g. `grid-3`) belong to Advanced Themer, not CF.
- Two fluid bases can coexist: Bricks Style Manager scale basis 1440 px vs Advanced Themer clamp variables 1600 px.
  Pick one.
- Fixed `columns-min-*` classes can overflow on mobile; prefer `repeat(auto-fit, minmax(min(100%, X), 1fr))`.

## HTML/CSS conversion
- The `background:` shorthand (colour only) is converted to custom CSS instead of `_background.color`; write
  `background-color:`.
- The converter only maps section / container / block / button markers; add accordions, tabs, sliders afterwards as
  real nestable elements.
