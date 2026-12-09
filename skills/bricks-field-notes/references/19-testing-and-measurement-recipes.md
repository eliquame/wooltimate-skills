# 19 – Testing and measurement recipes (Bricks + WooCommerce)

**When to read:** you need proof that a Bricks / Woo change works or what it costs – beyond `preview-render` – on a
local or development copy. Lab setup (HTTPS, mail, logs): 14. Methods only; no long scripts.

Measured on Bricks 2.4.6 / 2.5, WooCommerce 11.3, WordPress 7.1, local Docker (2026-12). Code below is for test
sites; on a live site code goes through the site's own code-approval path.

## Per-request counter (queries, time, memory)
A tiny mu-plugin prints one HTML comment only when a URL parameter is present and the request is not AJAX / REST:

```php
add_action( 'shutdown', function () {
	if ( ! isset( $_GET['perf'] ) || wp_doing_ajax() || ( defined( 'REST_REQUEST' ) && REST_REQUEST ) ) {
		return;
	}
	global $wpdb;
	printf( "\n<!-- q=%d ms=%.0f mb=%.1f -->", $wpdb->num_queries,
		( microtime( true ) - $_SERVER['REQUEST_TIME_FLOAT'] ) * 1000, memory_get_peak_usage() / 1048576 );
}, PHP_INT_MAX );
```
- Fetch each URL 6× with the **same cookie jar** (same cart / session), drop the first (cold). Record HTML bytes, tag
  count, `brxe-` count, CSS / JS file counts next to `q` / `ms` / `mb`. Delete the file afterwards.
- Extension tests: guard every own hook with "is this my test page / element" (title prefix or own `_cssId` prefix);
  then the HTML of untouched pages (cart, shop, account) must be byte-identical before / after install – only random
  element ids differ, as between two plain requests.

## Browser probe for Woo v2 (Playwright, headless Chromium)
- Collect `pageerror` and console errors. Log `wc-ajax` request names (`page.on('request')`, the part after
  `wc-ajax=`) – shows which route ran (`apply_coupon`, `update_order_review`, `bricks_get_woo_dynamic_fragments`).
- "No reload" proof: set `window.__mark = 1` before the action, check it afterwards and count navigation requests.
- Add to cart: `GET ?add-to-cart=<id>`, then wait for `networkidle`.
- Payment / shipping radios are visually hidden: click `label[for=payment_method_<id>]`.
- Place order: `Promise.all([page.waitForURL(/order-received|order-pay/), page.click('#place_order')])`; on failure
  read `.woocommerce-error, .woocommerce-NoticeGroup`.
- Fill fields by `name` / `#billing_*` – Bricks prints duplicate ids on v2 fields (05).
- If the bundled browser is missing, point `executablePath` at an installed Chromium.

## Multistep checkout selectors
Active step `.brx-checkout-step--active` (`data-step-id`: account-login, customer-info, shipping, extras, order-review,
payment); nav items `.brx-checkout-step-nav-item` with `is-active` / `is-disabled` / `is-complete(d)` and
`aria-disabled` / `aria-current`; Next / Back are the `.brxe-button`s inside the active step. A click on an unreached
nav item does nothing; the URL hash never changes; the step event fires on `document.body` (05).

## Dynamic Fragment test with stale HTML
- AJAX add: `POST /?wc-ajax=add_to_cart` (`product_id`, `quantity`), then
  `jQuery(document.body).trigger('added_to_cart', …)`.
- Listen on `document.body` for `bricks/woocommerce/fragments/refreshed` and `…/cart-contents-changed`.
- Simulate a cached page: `page.route(url, r => r.fulfill({ body: <empty-cart HTML> }))` for a session whose cart is
  full – the fragment must correct itself by cart hash. Also test remove → `goBack()`.

## Mail check on a dev site (Mailpit REST)
`GET /api/v1/messages?limit=50` before and after the action, diff by message id, read one with
`GET /api/v1/message/<id>` (to, subject, text). Test recipients only.

## Dynamic tag matrix (WP-CLI, read-only)
`wp_set_current_user(0)` (visitor), set the context (`$post`, the queried object,
`\Bricks\Database::$page_data['preview_or_post_id']`), render tags × contexts (post, product, term archive, user
loop, repeater row, media). Output one line per result: `context<TAB>tag<TAB>value` (whitespace collapsed, cut at 220
chars) and classify: value / empty / literal (`&#123;` = printed as text) / error.
- **Baseline (2.4.6):** all 367 registered tags (Bricks + Woo + ACF + BU) in post and product context as a visitor gave
  **0 PHP errors**. A page that fatals on tags therefore points at a custom or third-party provider (08).

## Headless page measurement
Cold cache, 1440×900 and 390×844 (DPR 2), one run per page; TTFB separately from 4 curl runs (drop the first). Browser
TTFB is ~2× curl (TLS + cold PHP). Local Docker absolute times are not visitor numbers – compare ratios and bytes.
Checks worth automating: horizontal overflow (`scrollWidth` equals the viewport), no `href` / `data-href` pointing at
`/wp-json/`. Write outputs to your own scratch folder, not a shared `/tmp` (14).

## Woo v2 vs classic Bricks (v1) vs WooCommerce Blocks (method + result)
Guest, warm cache, 3–5 runs, no object cache, same cart. Bricks 2.4.6, WC 11.3.1.

| Page | Blocks | Classic Bricks (v1) | v2 |
|---|---|---|---|
| Cart | 337 KB / 156 q / 173–242 ms | 125 KB / 137 q / 134–147 ms | 137 KB / 158 q / ~180 ms |
| Checkout | – / 147 q / 152–166 ms | 336 KB* / 153 q / 157–170 ms | 179 KB / 152 q / ~190 ms |
| Account (guest) | – / 140 q | – / 129 q / 127–132 ms | 54 KB / 146 q / ~155 ms |

\* block JS probably still loaded (see 12). Reading: v2 HTML is smaller than Blocks; server-side v2 is ~10–25 %
(20–40 ms, 10–20 queries) slower than v1 because of state elements and conditions – not noticeable to a buyer, so
performance is no argument for v1.

## Filter index sits at 0 % for hours (cause, Bricks 2.5)
- With `max_execution_time = 0` Bricks falls back to a **20 s budget counted from the request start**; in its shadow
  pass the time already spent rendering the page is used up first, and progress is saved only at batch end – a large
  first job can stay at 0 % for hours.
- The admin-ajax worker runs only with an admin cookie: if nobody opens wp-admin, WP-Cron (on traffic) is the only
  worker.
- **Do:** on a live site a real system cron (`DISABLE_WP_CRON` + a cron job calling `wp-cron.php`); no full reindex
  after imports; there is no index-status reader – never start a reindex "to have a look"; before hand-over check for
  `<input type="checkbox">` in each checkbox filter (03).

## What the 2.5 shop measurement found (front end)
- Content pages without Woo elements still loaded Bricks' `woocommerce-layer.min.css` (135 KB, ~13 % used) and
  `integrations/woocommerce.min.js` (100 KB) and fired `POST ?wc-ajax=get_refreshed_fragments` (~180 ms) on every page –
  header counters (mini cart, wishlist, compare) pull them in.
- Product-card template images were `loading="lazy"` in every instance, including the first, above-the-fold row
  (`fetchpriority="high"` only on the first card): make the first row eager (hero rule in 09).
- WordPress `global-styles` inline CSS (~20 KB) and `classic-theme-styles` printed on Bricks pages without blocks;
  jQuery in the head without `defer`. Report as findings; fixes are admin / code decisions.
