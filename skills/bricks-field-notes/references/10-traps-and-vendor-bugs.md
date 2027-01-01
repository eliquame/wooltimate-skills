# 10 – Traps and vendor bugs (one table)

All measured on Bricks 2.4.6 (2026-12) unless the version column says otherwise. "Bug" = reported or reportable to
Bricks; "trap" = works as designed but surprises. Details in the linked file.

| Symptom | Cause | Workaround | Kind | File |
|---|---|---|---|---|
| Element silently gone after a non-admin / AI save | kses turns condition `<` / `>` into `&lt;` / `&gt;`; condition never matches | `==`, `!=`, `empty`, `empty_not` | bug (high) | 06 |
| Element hidden, nothing in builder | unknown condition key → fail-closed | check key spelling against registered keys | trap | 06 |
| Tag prints as literal `{…}` | `:raw` means "print literally" since 2.1; Academy examples still use it | drop `:raw` | doc bug | 02 |
| `@pad:2` gives `01` not `001` | pads to total width | `@pad:N` = width | doc bug | 02 |
| Unknown tag stays visible | not replaced (docs say emptied) | fix tag name | doc bug | 02 |
| Same-day date comparison flips | date-only → timestamp gets current time of day | compare `Ymd` | bug | 02 |
| Drafts shown to visitors | ACF relationship / post-object loop ignores status | `acf/format_value` filter to published | bug (privacy) | 02 |
| `{wp_user_email}` visible to anyone | user-loop tags are not visitor-gated | no e-mail tags in public user loops | trap (privacy) | 02 |
| `is_cart()` true on a normal page | free-shipping tags define `WOOCOMMERCE_CART` | place tags after cart-dependent elements | bug | 02 |
| "Free" shipping shown while charged | `{woo_cart_shipping_total_amount}` | cart totals element | bug | 02 |
| `{site_title:link}` links to current post | link modifier uses current post | `<a href="{site_url}">` | doc gap | 02 |
| PHP fatal in `bricks_render_dynamic_data( …, 'image')` | image context returns array | `Providers::render_tag()` | bug | 02 |
| Filters do nothing, no error | filter tables created only on `admin_init` | one admin page load, then re-save filter pages | bug | 03 |
| URL filter ignored | draft host page; or comma multi-value form | publish; `a[]=x&a[]=y` | trap / doc gap | 03 |
| Second loop's filter state lost on reload | filtering one loop rewrites URL with its params only | one filtered loop per page | bug | 03 |
| Parent term disabled in hierarchical filter | count = direct assignments only | – | bug | 03 |
| Filter counts include drafts / other post types | empty object ids → whole-index count | – | bug | 03 |
| Reset button still visible | `hideOnNoFilter` only disables | CSS on `.brx-no-active-filter` | doc bug | 03 |
| Custom labels ignored for rating filter | `labelMapping` not applied to `wcRating` | – | bug | 03 |
| Woo filter labels untranslated, odd characters | direction marks in product type labels | custom labels | bug | 03 |
| Search redirect URL carries source query string | Enter-redirect appends query | – | bug | 03 |
| 12-hour time picker on 24-hour locale | datepicker `time_24hr:false` | – | bug | 03 |
| Loop shows everything | malformed `tax_query` rows dropped silently | `"taxonomy::id"` strings | bug (DX) | 03 |
| Page empty, CSS regeneration aborts | `post_type` string in `bricks/posts/query_vars` | always an array | trap | 03 |
| CSS for a state vanished | pseudo-class removed from site list | re-add; check usage before removing | trap | 04 |
| Class override too weak | selector qualified `.x.brxe-button` | match specificity | trap | 04 |
| Theme style typo saved, no effect | create does not validate section keys | copy keys; update validates | bug | 04 |
| Write fails "stale ownership" though resource unchanged | one shared design version for all resources | re-read before write | trap | 04 |
| Read-back custom CSS differs from sent | `%root%` normalised; props lifted into controls | expected | trap | 04 |
| Interaction target `#brxe-<id>` not found | unstyled element has no id in HTML | class / `_cssId` | trap | 04 |
| Responsive `perPage` rejected via Abilities | only CSS-generating keys take breakpoint suffix | builder | bug | 04 |
| Woo v2 element names unknown | setting `woocommerceUseAdvancedModularElements` off | enable (admin) | trap | 05 |
| Bricks rejects its own Woo preset | unregistered keys in presets (`_rowGap`, `commonFieldStylesRequiredMarkerColor`) | strip them | bug | 05 |
| JS listener on `document` never fires | Woo events dispatched on `document.body` without bubbles | listen on `document.body` | doc gap | 05 |
| Field has no accessible name | `hideLabel` deletes the label | `screen-reader-text` class | bug (a11y) | 05 |
| Duplicate `id` attributes on checkout fields | root id copied into field attributes | target by `name` | bug | 05 |
| Step validation blocks silently | `validateBeforeLeave` shows no message | own notice | bug (a11y) | 05 |
| Multistep: focus not moved on Next (2.4.6; fixed in 2.5.1) | `autoFocusFirstField` only on load | update Bricks, or listen to step-changed | bug (a11y) | 05 |
| Multistep Next / Back dead from the keyboard (2.5.1) | preset prints `<span role="button">` without a key handler | `tag: "button"` on each button | bug (a11y) | 20 |
| Thank-you heading on failed order; empty payment row on free order | preset conditions | add conditions | bug | 05 |
| Dynamic Fragment does nothing | inside component or loop | header / content / footer only | trap | 05 |
| Popup button opens nothing | popup has no display condition / is draft | condition + publish | trap | 06 |
| Invalid interaction stored | embedded `_interactions` not validated | dedicated interaction ability | bug | 06 |
| Component loop count 0 | runtime loop id suffix `-<instanceId>` | `{query_results_count}` without id | trap | 01 |
| Instance image / icon / link empty | connected property without default | give defaults | trap | 01 |
| Tag reference broken after component create | ids inside tags not remapped | fix after create | bug | 01 |
| Infinite render risk | circular component nesting accepted | check before nesting | bug (high) | 01 |
| Bricks content write "lost" | no builder capability → `update_post_metadata` returns false | run as builder user, read back | trap | 08 |
| Whole page fatals with custom provider | hyphen in provider key | letters / digits only | bug | 08 |
| Custom element JS never runs on frontend | `$scripts` builder-only (docs say frontend) | own `DOMContentLoaded` init | doc bug | 08 |
| Modifiers / `@fallback` ignored on custom tag | 3-filter method has no modifier pipeline | provider class or parse yourself | doc gap | 08 |
| Pagination empty for custom query | Pagination supports only built-in types | 3 pagination filters | doc gap | 08 |
| Custom query runs twice | pagination re-queries | cache in `query/run` | trap | 08 |
| Same id on every loop item | custom `_cssId` on looped element | use a class | trap | 08 |
| Element type list empty labels, `nestable:false` | ability reads unloaded element registry | search by name | bug | 08 |
| Hook from docs does nothing | hook exists only in 2.5+ | check version | doc bug | 08 |
| Extra queries on every page | swatches, template meta, image sizes, SVG | see table | bug | 09 |
| Form `wp_mail` fails on dev host | default sender rejected | set `From:` | trap | 07 |
| Shop-grid template preview shows "Hello world" posts | `is_archive_main_query` without `post_type` / `posts_per_page` | add both | trap | 12 |
| Cart / checkout page heavy although a Bricks template renders it | Woo block content still loads its JS / i18n | classic shortcodes as page content | trap | 12 |
| `woocommerce-notice` unknown element | setting `woocommerceUseBricksWooNotice` off | enable | trap | 12 |
| v2 Woo element ignores its class's background / radius | element-level preset styles win | set them to `null` | trap | 12 |
| No shipping-class tag or condition | Woo shipping class is `show_ui:false` | custom tag | gap | 12 |
| Popup vertical position key "not found" | Bricks' key is misspelt `popupJustifyConent` | use the misspelt key | bug | 13 |
| `filterGroupLabel` refused on search / range filter (2.5) | not a control of those elements | separate text label | trap | 03 |
| Checkbox filters empty, range 0–100 after a full reindex | rebuild runs on cron / admin requests, hours on large catalogues | wait; check `<input type="checkbox">` in HTML | trap | 03 |
| HTTPS warning in wp-admin although the site is HTTPS | `Admin::admin_notices()` checks only the `siteurl` **option** for `http://`; with a `WP_SITEURL` constant it still links to Settings > General | fix the option (search-replace) or dismiss (`bricks_https_notice_dismissed`); shown to `manage_options` users only | trap | – |
