# 17 – Shop UI patterns (measured)

**When to read:** styling a product page, product card, mini cart, account or checkout on a Bricks + WooCommerce shop,
or a "Buy now" / checkout link lands on the wrong page. Grid and cart basics: 12; popup layout, `:has()` hiding, sticky
bar, `product-rating` colours: 13.

Measured on Bricks 2.4.6 and 2.5 with WooCommerce 11.3 (2026-12), demo shop and a copy of a real shop.

## CSS in global classes
- **Comma lists:** Bricks prefixes every comma part with the class: `& a, & b` becomes `.x a, .x & b` (invalid). Write
  `& a, b`. When `&` must sit at the root of a part (`&[data-x] …`), no comma list – one rule per selector.
- **A class added by an interaction gets no CSS.** A global class's CSS is printed only if the class sits on an element
  at render time; a BEM modifier added with `toggleAttribute` (key `class`, e.g. `--filters-open`) has no rules on the
  page – silently. Put the rules under the always-present parent class: `&.parent--open .child {…}`.
- **Off-canvas filters with one filter set:** at the sidebar breakpoint the panel is `position:fixed` +
  `translateX`, the state class goes on the common parent; in a fixed-height flex column use `flex-wrap:nowrap`. Add
  yourself: Esc to close, `aria-expanded` on the opener, background scroll lock (not built in that round).
- **Scale generator:** a large base with a small ratio produced `clamp(1.1rem, …, 1rem)` (min > max) for the small
  steps – check generated values.

## Scroll-spy navigation
One interaction **per section** (`enterView`, root margin about `-45% 0px -50% 0px`) that writes the nav's
`data-current` attribute (`setAttribute`); colour the active link from the nav class: `&[data-current="x"] [href="#x"]`.
Adding / removing a class per link races (separate observers, order not guaranteed) – avoid.

## Product page purchase area
- **Sticky gallery:** `position:sticky; top:calc(<header height> + <gap>)` on the class; `position:relative` at the
  stacking breakpoint.
- **Quantity pill:** markup `div.quantity > input.qty + span.minus + span.plus` – style the wrapper. The
  `.single_add_to_cart_button` has a 10 px top margin that shifts the row: `margin:0`.
- **Variable product, "quantity | Add to cart | Buy now" in one row:** flex fails (the variation table sits inside the
  same form and gets squeezed). Form `width:100%`; button row right padding `calc(38% + <gap>/2)`; second button
  `position:absolute; right:0; bottom:0`; on mobile `position:static`.
- **Review stars:** `product-reviews` `starsBackgroundColor` (empty stars, also in the review form) and
  `starsFillColor`. On a card: `& .star-rating::before` = empty layer, `& .star-rating span::before` = filled layer.
  "A 1-star review shows 1 dark + 4 yellow stars" = the empty layer was coloured.
- **Accordion `titleTag`:** schema default says `h3`, the element prints `h5` (2.4.6) – always set it.
- **Headings:** an empty cart page printed no `h1` (cart template needs one); keep filter-group titles one level
  (`h2` / `h3`) under the listing title.

## AJAX add to cart, result count, mini cart
- Bricks' AJAX button class is `brx_ajax_add_to_cart` (not Woo's `ajax_add_to_cart`) – target that.
- `hideViewCart` prints invalid CSS (`display: 1`) – hide with `& .added_to_cart {display:none}`.
- In the "added" state Woo's font check mark (`::after`) appears beside an SVG icon and widens icon-only buttons:
  `& .button::after {display:none}`.
- Card buttons by type / stock: two `product-add-to-cart` elements with `_conditions` on `woo_product_type` and
  `woo_product_stock_status` (outer array OR, inner AND); variable or sold-out → an icon link to the product.
- `woocommerce-products-total-results` does **not** update on AJAX filtering (main-query loop + query filters) – it keeps
  the first count. Use a text with `{query_results_count:<loop id>}`.
- **Mini cart off-canvas:** `woocommerce-mini-cart` + `openMiniCartOnAddedToCart` + `cartDetailsOffCanvas:"right"`;
  panel title via `& .cart-detail::before` with `content`; Woo's 40 px `line-height` on buttons / selects must be
  overridden in the class; close × = a "+" rotated `rotateZ:"45deg"`. Empty-state template (2.5): 15.

## Speculative loading breaks "Buy now" / checkout links
- **Symptom:** "Buy now" adds to the cart but lands on the cart page; curl or another page works.
- **Cause:** WordPress speculative loading (WP 6.8+, eagerness `conservative`) prefetches the checkout on
  `pointerdown` – with an empty cart and no cookie – Woo answers 302 → cart, and Chrome reuses that prefetched answer
  after the form redirect. The request carries `Sec-Purpose: prefetch` (browser network log).
- **Measured:** `no-prefetch` on the button alone did **not** help, because the header's "Checkout" menu item points to
  the same URL and Chrome keys the prefetch by URL. It worked once **every** link to that URL had it.
- **Do:** `no-prefetch` class on every cart / checkout / account link (buttons, menu items, a sticky mobile "To
  checkout" bar), or exclude the paths site-wide (code via the site's code-approval path, use the shop's real slugs):

```php
add_filter( 'wp_speculation_rules_href_exclude_paths', function ( $paths ) {
	return array_merge( $paths, array( '/cart/*', '/checkout/*', '/my-account/*' ) );
} );
```
  Add-to-cart (`?add-to-cart=`) and filter-parameter links: the class.

## Account v2 / cart v2 behaviour (measured 2.4.6)
- Another customer's order on `view-order` → "Invalid order" (ownership is checked).
- Lost password → confirmation → new password (mail) works; address and account edits save.
- The Register state renders only when WooCommerce registration on "My account" is on.
- `stepperLayout` (`inline`, `stepper-left`, `stepper-right`) only changes CSS.
- Cart quantity updates via AJAX; `0` removes the row; two coupons at once, each with its own remove icon.
- Hungarian: `{woo_cart_item_save}` comes out as "{amount} mentése" (verb "save") – set your own text, e.g.
  "Megtakarítás: {amount}". Account navigation and several field labels stay English without WooCommerce's Hungarian
  language pack – set labels in the controls.

## Popup context
- Tags inside a popup resolve against the **host page**: `{post_title}` = the host; host ACF fields only if the host has
  that field group (measured: published popup with a page condition; AJAX / loop popups not measured).
- A popup's HTML is printed (hidden) on every page where its condition matches – keep conditions narrow for heavy
  popups; one with two classic nav menus added 10–12 queries per page.

## Accessibility of shop output (Bricks 2.5 + WC 11.3)
- Every checkbox filter's (visually hidden) `<legend>` read "Filter - Checkbox", radio filters "Filter - Radio": the
  legend comes from the element label. Give each filter group an accessible name equal to its visible title.
- Rating filter options print Woo's untranslated "Rated N out of 5", counts are cumulative, a 0-result option still
  shows – translate the string, hide 0-count options.
- Global settings worth checking: `disableSkipLinks` (removes the skip link), `smoothScroll`; slider auto scroll and
  Lottie need a `prefers-reduced-motion` answer.
