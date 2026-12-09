# Performance: probes, cache priming, asset diet, LCP, safe rollout

**When to read:** a slow shop page after the first pass of guide `diagnostics` (measuring mode, `diag-plugin-load`,
`diag-page-weight`) – when you know *where* but not *what*, or you are about to propose speed code. Where code goes and
how: guide `code-placement`. Bricks-specific sinks and hook timing: skill `bricks-field-notes`,
`references/09-performance.md`. Numbers below are patterns, not targets – measure on the site at hand.

## Measuring beyond the diag tools
| Need | Probe (temporary snippet, read-only, no outgoing call, active only with a query switch such as `?probe=1`) |
|---|---|
| "This call site makes N queries – reading what?" | a `query` filter + `debug_backtrace( DEBUG_BACKTRACE_IGNORE_ARGS, 30 )`; count the query **shape** (numbers / strings → `?`) per caller chain; print the top list as an HTML comment in the footer; read it with one page fetch |
| Which option names are read but missing | the same filter, collecting `option_name = '…'` |
| Who does the work inside `init` | record the first `wp-content` frame while `doing_action( 'init' )` |
| Where the PHP time goes | a hook timer: on `wp_loaded` put markers on the existing priorities of one hook (`init`, `wp_head`, `wp_enqueue_scripts`, a product-loop hook) and print time + query count per priority |
Remove the probe with its undo when done. Prefer a probe over guessing from file:line.

**Queries are not time.** Cutting the query count a lot can move the response time only a little when PHP time is spread
over many small callbacks. If no single hook dominates, the next step is a full-page cache plus a persistent object
cache (owner / host decision), not another snippet.

### Measuring traps
- The first request after a change is cold – judge the 2nd and 3rd (guide `diagnostics`).
- Check the HTTP status first: a 404 path also fills a small sample.
- The measuring mode keeps a running average; the "after" value of a change is `(n2·avg2 − n1·avg1) / (n2 − n1)`.
  A code proposal's test load requests a page too – it lands in the sample.
- Never switch a plugin setting per request with an `option_*` filter to compare: plugins that save their options on
  the front end (some do, on every visit) store the filtered value for good.
- The server-side preview is not the page: verify images, scripts and markup on the fetched HTML.

## N+1: "different each time" or "the same again"
A call site whose count equals a list length has one of two causes:
- **A different object per item** (meta, terms, thumbnails, options): prime once before the loop –
  `update_meta_cache()`, `update_termmeta_cache()`, `_prime_post_caches()`, `update_post_thumbnail_cache( $query )`,
  `wp_prime_option_caches()`.
- **The same missing object again** (a stored id of a deleted post / term): WordPress does not remember "not found" for
  posts, so priming cannot help. Fix the data (the person decides) or memoise per request (a static array, a re-entry
  guard in a `get_post_metadata` filter).

## Option priming – typical targets on shops
`wp_prime_option_caches( [ … ] )` (WP 6.4+) turns many single reads into one; missing names land in `notoptions`.
- Carrier / pickup-point plugins reading credential and setting options per courier, often under two name forms (new
  prefixed and legacy), unused couriers included.
- ACF options-page fields: two option reads per field (`options_<name>`, `_options_<name>`); field-name lookups → ACF
  Local JSON (guide `acf`).
- Themes that read one option per global attribute (`<prefix>_pa_<attribute>_…`): build the list from
  `wc_get_attribute_taxonomy_names()`.
- Disabled experiments / feature flags read one by one (builders, coupon and form plugins), image-size options.
- Product lists: thumbnails per card → `update_post_thumbnail_cache()` on `the_posts`; product gallery →
  `_prime_post_caches( $image_ids, false, true )`.
- Update / licence clients reading during `plugins_loaded`: only a mu-plugin runs early enough – or the person switches
  the client off.
**Timing:** priming must run before the first read. Values registered on `init` (image sizes and similar) need a second,
late `init` pass – the measured hook pair is in bricks-field-notes `09-performance.md`; do not rely on
`after_setup_theme` alone.

## Code shape for speed snippets
- **Guard correctly.** A conditional declaration works: `if ( ! function_exists( 'x' ) ) { function x() { … } }`.
  An early-return guard does **not**: `if ( function_exists( 'x' ) ) { return; }` followed by a top-level
  `function x()` in the same file always returns, because PHP defines top-level functions of a file when it compiles
  it, before that line runs – the file loads and does nothing. For a whole file use a constant:
  `if ( defined( 'X_LOADED' ) ) { return; } define( 'X_LOADED', true );`.
- Code that may load after `init` (some snippet plugins): `did_action( 'init' ) ? x() : add_action( 'init', 'x', 9999 );`.
- Load a builder-dependent class inside its registration hook (lazy `require`), so switching the builder off does not
  fatal; a missing companion file must show (a marker / report), not vanish behind `file_exists()`.
- Prove it runs with an HTML comment from `wp_footer` and one page fetch – a shortcode marker is refused and does not
  run in the preview.

## Asset diet
- Dequeue on `wp_enqueue_scripts` late (e.g. 999) by handle or by a `src` fragment, guarded by
  `is_woocommerce()` / `is_cart()` / `is_checkout()` / `is_account_page()`; never in the builder editor, admin, AJAX or
  REST. Keep the list filterable and print a `<!-- removed: … -->` comment while testing.
- **Never remove:** order attribution / source tracking, cart, checkout, mail, payment, anything that calls out.
- The gain is in the browser (fewer requests, less CSS / JS); TTFB does not change.
- **`global-styles` trap:** remove the block global styles only where no block renders – a theme HTML block, template
  part or widget can render blocks (e.g. a product collection whose `is-layout-flex` / `is-layout-grid` rules live in
  global styles). Checking `post_content` is not enough; look at the page before going live.
- Builder "next generation" element CSS loaded on every page can be dropped where the page has none of those elements.
- A render-blocking third-party script at the top of `<body>`: owner via `diag-page-weight` (`assets_by_owner` →
  `external:<host>`) and `diag-hooks {"hook": "wp_body_open"}`; defer / limit to the form's page / load after consent is
  the owner's decision.

## LCP image
- The main image (hero, product image) must be eager with `fetchpriority="high"`; product-card images of the first row
  eager, the rest lazy. Builders: their image `loading` setting (bricks-field-notes `09`).
- **Theme JS lazy-load on the LCP image** (`src` a tiny placeholder, real URL in `data-src` / `data-srcset`): image
  attribute filters do not help – the theme rewrites the HTML later. What works: an output buffer from
  `template_redirect` (priority 0), only on the matching page type, rewriting only the **first** high-priority lazy
  `<img>` (`data-*` → `src` / `srcset`, drop the lazy class). Verify with the fetched HTML.
- Often the bigger win: re-compress oversized images (a banner served much heavier than its display size).

## Page weight from WooCommerce Interactivity state
- Symptom: a page is sometimes far heavier and slower; one `<script id="wp-script-module-data-@wordpress/interactivity">`
  holds full product objects (description, images, attributes) of every product a WooCommerce block rendered.
- Product Collection on a page: any content or settings write invalidates the block cache, and the **first** visitor
  after it gets the cold, heavy render. Three quick downloads are all warm – fetch right after a write to see it.
- Blog / archive pages: a theme's automatic excerpt runs `do_blocks()` on posts without a manual excerpt; WooCommerce
  blocks inside those posts render, the HTML is thrown away, the state stays in the footer.
- Fixes: a manual excerpt on those posts, or `excerpt_remove_blocks()` in the theme's excerpt; for the collection, a
  filter on `script_module_data_@wordpress/interactivity` that empties product `description`, or a lighter list block.

## Caches
- A persistent object cache is the largest no-code step. Check `diag-environment`: a drop-in can fall back to a
  non-persistent cache silently while the host panel says "on"; a Redis host written as a name may be slower than its
  IP. A full OPcache (restarts) → raise `opcache.memory_consumption` (host).
- Page cache: exclude cart, checkout, account and the MCP endpoint; cookies set on every view bypass it.

## Safe rollout on a live shop
1. Backup (the person / host). 2. Try on staging or a copy. 3. **One change at a time**, each as its own small
mu-plugin or snippet. 4. Measure 3 pages × 3 runs before and after (same pages, warm). 5. Keep only what measurably
helps; **revert by removing the file** (undo the change) – never stack a second copy. Going live is a separate step
with its own approval (guide `live-change`).
