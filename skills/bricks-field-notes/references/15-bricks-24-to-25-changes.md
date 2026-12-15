# 15 – Bricks 2.4.6 → 2.5: what changed for building and debugging

**When to read:** the site runs Bricks 2.5 or is being upgraded, or a note in 01–14 / a plugin guide says "2.4.x".

Basis (2026-12): Bricks 2.5 on a clean lab site and on a copy of a real shop, WooCommerce 11.3, WordPress 7.1, Bricks
Ultimate 2.5.5. **docs** = Bricks 2.5 changelog, not re-measured; **measured** = rendered / stored and read back.

## Breaking changes (docs) – re-check after the upgrade
| Area | Change | Do after upgrading |
|---|---|---|
| `search` element | separate controls (submit, overlay trigger / submit, close), new default CSS, SVG close icon | restyle and test every search |
| Form checkbox / radio groups | now `fieldset` + `legend` | custom CSS / JS aimed at the old wrapper breaks – re-check |
| Form select | no multiple values any more | filter `bricks/form/select/allow_multiple` restores it |
| "Disable global classes" setting | deprecated – role permissions decide | do not look for the setting |
| "Conflict-safe saving" setting | removed, always on | – |

## Off by default / experimental – do not claim a feature the setting does not show
| Feature | Setting (measured key) | Default |
|---|---|---|
| Drafts, site versions, read-only client review link (1–30 days), "Explore alternatives" | `enableDrafts`, `enableReviewLinks` | off (experimental) |
| CSS Sync | Settings → Builder → CSS sync | opt-in; Bricks' AI abilities respect "off" |
| Woo v2 modular elements (Cart / Checkout / Account v2) | `woocommerceUseAdvancedModularElements` | still experimental, opt-in (05) |
| Variation-aware attribute stock filter | `woocommerceVariationAwareAttributeStockFilter` | off |
| Global data history | `disableGlobalDataHistory` | history on |
| Media health checks (oversized, missing alt, outdated) | `builderMediaHealth*` | – |

Switching any of these is an admin setting – tell the person.

## New on the person's side (knowing is enough)
- **Global data revisions:** classes, variables, palettes, theme styles, components, queries, filters – last 20 and 90
  days. "Can a deleted class / variable come back?" – yes, from the revisions in the builder.
- Structure panel search (Ctrl+F; prefixes for id, class, attribute, tag, dynamic data) + "Generate classes" (BEM
  suggestion), undo / redo list of 10 + History panel, Command Palette (Ctrl+K), custom shortcuts, server-side page
  switcher search.

## Query filters (docs; measured where noted)
- Global query filters + Filter Manager (writing them through Wooltimate AI: 16).
- `filter-geolocation` (radius search, Google / Leaflet map, ACF / Meta Box coordinate field, `{filter_geo_distance}`,
  sort by distance) – not measured.
- Collapsible checkbox hierarchy – **measured**: renders only once the taxonomy really has child terms. Child-term
  counts, default filter value (not measured), datepicker start / end, search "match any word", option label / count
  styling.
- AJAX pagination: browser back / forward, scroll-to, load more / infinite scroll inside an AJAX popup.
- Reindex API exists; the index still rebuilds in the background – stall cause in 19, empty-checkbox trap in 03.

## Components (docs unless noted)
- Repeater property (2 levels), property as dynamic data `{prop.key}`, auto properties from content, style variant via a
  global class, "unlink all", categories, element-type filter. **Not measured.**
- Components as Gutenberg blocks: no longer experimental (behaviour: 01).
- `%selector%` in element custom CSS – **measured:** stored unreplaced through the API (only `%root%` is replaced). Use
  `%root%` or the real `#brxe-<id>`.

## WooCommerce
- **Mini cart empty state (measured):** a `section` template + the header mini cart's `emptyCartTemplate`; with "Hide if
  empty" the element gets the class `hide-empty-cart`. Undoable write.
- Docs: price updates on variation choice; style controls for checkout / order / thank-you / view order + Theme Style
  Woo form fields; product gallery vertical thumbnail slider; upsell price above quantity; variations of unpublished
  products no longer appear in upsells / cross-sells.
- Measured setting keys: `woocommerceUseQtyInLoop` (12), `woocommerceUseVariationSwatches` (query cost 09, clash with BU
  swatches 18), `woocommerceVariationAwareAttributeStockFilter`.
- Element names differ from the Academy schema (measured on 2.4.6): `woocommerce-item-data` is
  `woocommerce-cart-item-data` / `woocommerce-order-item-data`; order-withdrawal elements and `woocommerce-template-hook`
  exist only when WooCommerce's withdrawal feature is present (WC 11.1+). List element types before trusting a doc name.

## Media and front end (docs; preload measured)
Media-browser image optimisation (JPEG / PNG / WebP / AVIF, bulk, copy or in place), lazy background images / videos,
background image **preload** (measured: works – recipe in the `wooltimate` skill, 2.5 recipes), background video per
breakpoint, popup styles from external CSS, less layout shift in accordion / tabs, Google Fonts outside the media
library.

## Element keys measured on 2.5 (rendered through the MCP)
| Element / key | Output / note |
|---|---|
| `slider-nested` `autoScroll:{speed, pauseOnHover}` | auto scroll works |
| `slider-nested` `perPage:<breakpoint>` | **accepted natively on 2.5** (2.4.6 refused it via Abilities – row in 10 is 2.4.6) |
| `slider-nested` in a loop | default height 50vh – set `height:"auto"` |
| `tabs-nested` `accordionLayoutAtBreakpoint:"mobile_landscape"` | `data-accordion-breakpoint="768"` |
| `image-gallery` masonry random + horizontal order | `data-sort-by="random"`, `data-brx-gallery-horizontal-order` |
| `pagination` text labels | "Next" / "Last" print; "First" is absent on page 1 (correct) |
| `lottie` external URL, loop | `data-script-args` |
| gradient stop with a variable | `var(--x, #fallback)` kept |
| CSS columns | `_columns`, `_columnGap` |
| `_cssFilters` | grayscale in `%`; drop shadow key is `drop-shadow:{values, color}` – `dropShadow` is stored and prints invalid CSS |
| interaction `animationRepeat:0` | `invalid_input` (~8 KB error); use 1+ |

Schema readers do not return the own content controls of `product-gallery`, `lottie`, `pagination`, `image-gallery`
(only shared style groups) – take key names from `bricks-academy-docs` or the element's source, and say when a key is
unverified.

## Bricks' own AI abilities (docs)
- 2.4.6: an ability save no longer alters unrelated Code elements without "Execute code"; partial HTML / CSS import kept;
  `manage_options` reported correctly. Write through abilities only on ≥ 2.4.6.
- 2.5: experimental flag removed; clearer refusal hints; scale ratio and variables regenerated together; CSS Sync "off"
  respected; breakpoint suffix refused on non-responsive theme-style keys; integers and draft / remote template ids on
  WP 7.2; bundle import follows the execute-code right; HTML right checked on element attributes / links; dynamic data
  in the Code element and query-editor PHP. **Retry what failed on 2.4.6 for "code" reasons before reporting it.**
- Constants seen in source: `BRICKS_DISABLE_MCP`, `BRICKS_ENABLE_PHP_ABILITIES` (off = every PHP path of the abilities
  refused), `BRICKS_LOCK_CODE_SIGNATURES`, `BRICKS_DANGEROUSLY_AUTO_SIGN_CODE_ON_BUILDER_SAVE` – flag the last one in an
  audit of a live site.

## Measured on 2.5, independent of the upgrade
- The `error` template **without conditions** serves the site's 404 pages with a real HTTP 404 – do not add a condition
  "to be safe".
- A term loop (`objectType:"term"`, `product_brand` / `product_cat`) with `{term_url}` builds brand / category index
  pages without code.

## Measured on 2.5 – HTML / CSS import and filters (2026-12-10)
- The 2.5 HTML/CSS converter turns `id="x"` into `_cssId`; `box-shadow` becomes a native setting; an image
  `background` and `border-left` stay in custom CSS – expect those as "kept as custom CSS", not as errors.
- `slider-nested` defaults to 50vh; inside a query loop set `height:auto` or the slides are cut.
- `filter-select` placeholder key is `placeholder`; `filterGroupLabel` exists only on some filters (`filter-checkbox`
  yes, `filter-search` no); `_cssFilters` keys are hyphenated.
- The 2.5 builder itself writes `%selector%` into element custom CSS – rewrite it to `%root%` before saving via the API.
- An empty `editor_mode` still renders the Bricks content (not a sign of "no Bricks data").
- Filter Manager writers (upsert / delete global filter) expect the `version` read by `list-global-filters` as
  `expectedVersion` (optimistic lock) – read first, then write with that value.
- WordPress itself: trashing the front page or the posts page resets Settings → Reading; restoring the page does not
  restore that setting – set it again by hand.
