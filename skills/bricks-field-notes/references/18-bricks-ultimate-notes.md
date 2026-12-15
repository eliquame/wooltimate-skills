# 18 – Bricks Ultimate: switches, interaction set, version notes

**When to read:** a site runs Bricks Ultimate (BU) and an element "does not exist", a BU loop is empty, the product page
behaves oddly (extra cart items, double swatches), or you audit a BU shop. Element keys, BU loops, tags, CSS weight:
skill `bricks-ultimate` (measured on BU 2.4.8) and the plugin guide `bricks-ultimate`; this file adds BU 2.5.5.

Measured on BU 2.5.5 with Bricks 2.5 and WooCommerce 11.3 (2026-12), a clean lab and a copy of a real shop; keys from
BU's source where marked.

## Which elements exist depends on switches
- One build registered 85 BU elements on the lab and 61 on the shop copy (273 vs 202 elements in total). The
  difference: element switches (`bu_active_els`, `bu_active_wcels`), module switches in `bu_settings` and companion
  plugins. **"No such element" → check the switch / plugin first, not the schema.**
- Module keys: `ultimate_query`, `product_atc`, `product_el`, `product_filter`, `related_prds`, `upcross_sells`,
  `cart_items`, `fsn`. Read them with `bu-settings-get` (Wooltimate AI); other "Misc" switches (admin bar, swatches,
  cookie lifetimes, data deletion …) are not readable that way – ask the person or report "unknown".
- "Every BU feature is on" was false on both sites measured – measure, do not repeat the claim.

| Defined in source, registered only when … | Elements |
|---|---|
| Saved items module (`save_for_later`) | the five Saved Items elements |
| Quantity pricing module | three Quantity Pricing elements |
| Free-shipping notice module (`fsn`) | `bu-free-shipping-bar`, `bu-free-shipping-notice` |
| own element switch / Request a Quote module | `bu-reviews-graph`, `bu-product-gallery-slider`, `bu-cb-atc`, `bu-add-to-quote` |
| an SEO plugin is active | `bu-breadcrumbs` |
| the form plugin is installed | form stylers `bu-cf7`, `-ff`, `-gf`, `-pf`, `-wsf`, `-wpf` |
| separate BU add-on plugins | Buy X Get Y and Product Add-ons elements |

## BU loops on 2.5.5
- `ultimate_query` **off** + wishlist / compare elements on = the wishlist / compare / recently-viewed loop renders
  **empty, no message**, while the buttons still print. Check `bu-settings-get` before building such a page.
- BU 2.5.5 adds its product-query keys to the Container / Div / Block schema **only when BU's "WooCommerce Query"
  switch is on**. Off: `query.wooQueryTpes` gets a BU error ("put the loop settings directly under settings"), the same
  key at top level a Bricks error ("not a registered setting") – together misleading; the switch is the cause. An
  invalid mode gets a precise list from BU. Through Wooltimate AI: `bu-element-keys` / `bu-element-set` (plugin guide).
- `buwooMiniCart` now appears in the loop-type list.
- `bu-compare-items` without `fields`: a placeholder in the builder, nothing for visitors.

## Interaction and condition set (from BU source, 2.5.5)
- **Triggers:** `breakpoint` (+ operator), `bu_ocp_open` / `bu_ocp_close`; wishlist `buwoo_added_to_wishlist`,
  `…removed…`, `…update…`; compare `bu_added_to_compare`, `…removed…`, `…update…`; bulk add to cart
  `bu_batc_selection_change | loading | loaded | submitting | success | error | complete`; Woo events (`adding_to_cart`,
  `added_to_cart`, `removed_from_cart`, `wc_fragments_refreshed`, `found_variation`, `update_checkout`, `empty_cart`,
  `cart_not_empty`, `applied_coupon`, `removed_coupon` and checkout pairs); shipping calculator (2); Fluent Forms /
  WS Form events only with that plugin active.
- **Actions:** on `found_variation` update SKU, weight, dimensions, `price_html`, variation description; `apply_coupon`,
  `remove_coupon`, `wishlists_to_cart`, `sync_burger`, `delete_wishlist` / `delete_compare`, `tooltip`.
- **Condition groups:** `buwooprd` (SKU, stock …), `buwoo`, `buwcpn`, `buwcord`, `buct`, `buterms`, `buedd`; `{is_*}` /
  `{has_*}` Woo tags.

## Product page behaviour
| Symptom | Cause | Do |
|---|---|---|
| "Buy now" puts 4 items in the cart instead of 3 | BU Frequently Bought Together hooks into the add-to-cart form (`woocommerce_after_add_to_cart_button`), so its products are submitted too | switch FBT off, or show related products as a cross-sell block |
| Two rows of swatch buttons | BU swatches replace Woo's `variable.php` while Bricks' `woocommerceUseVariationSwatches` is also on | keep exactly one swatch system (Bricks' off also removes its per-request attribute queries – 09) |
| Product views tracked twice, page cache harder | Woo's `wc_track_product_view` and BU both write the recently-viewed cookie | if Woo's recently-viewed widget is unused, remove Woo's tracker (`remove_action( 'template_redirect', 'wc_track_product_view', 20 )`) and check the BU loop still fills |
| `bu-atc` in a product loop is 184–284 px tall per card | it renders the full variation form | native `product-add-to-cart` + "Select options" link in loops |
| `bu-bestselling-badge` prints nothing | no sales / below `minSold` | expected |
| Shipping calculator shows US | `bu-shipping-cal` default country `US` | set the country; in a single-country shop leave it out |
| "Buy Now" in English | BU default string, untranslated | set the button text |
| Wishlist / compare clicks do nothing (HTTP 400) | AJAX handlers register only with a valid licence (unchanged in 2.5.5) | licence – the person |

## Versions: what changed by BU 2.5.5 (re-test)
| Item | Before 2.5.5 | 2.5.5 |
|---|---|---|
| Order tags `{bu_cust_order_*}`, `{bu_cust_billing_*}` (privacy) | could show another customer's data (skill `bricks-ultimate`, 02) | **fixed** – update; on older BU keep these tags off public templates |
| Out-of-context BU tags (`{buob_*}`, previous-order link) | filled from the host post | empty; `{bu_cust_order_total_price}` prints "0" instead of empty (cosmetic) |
| Front-end writes of `bu_settings`, forced Woo Brands option | on visitor requests | removed from the code (option watching not re-run) |
| BU JS per page | 9–11 files | 2–3; `bu-woo.min.css` only on the cart |
| Malformed `</div">` in swatches | yes | gone |

## Other BU facts
- **Woo template overrides with fake versions:** BU's `cart/mini-cart.php` and `single-product/add-to-cart/variable.php`
  declare very high version numbers, so WooCommerce's status page never reports them outdated. After a WooCommerce
  update compare them with core by hand.
- BU filters the arguments of Bricks' own abilities (`wp_register_ability_args`): with BU active, Bricks' ability
  schemas can differ from a site without BU; some show as `bricksultimate` in ability lists.
- `bu_woo_query_forbidden` on a whole-page save (16): on one local copy it vanished after the BU licence domain was
  registered.
- Do not swap look-alikes: Bricks `offcanvas` ↔ `bu-off-canvas`, `breadcrumbs` ↔ `bu-breadcrumbs`; Bricks query
  filters and WP Grid Builder facets on one site are two separate indexes – say which one you write.
- BU config post types (order bumps, linked variations) are `public` but not content – leave them out of SEO / content
  audits.
- **Labels (a11y):** wishlist / compare icons carry English `aria-label`s; the compare button's visible text and its
  `aria-label` differ (WCAG 2.5.3); the wishlist button is `<a href="<product URL>" role="button">`. Fill BU's label
  fields in the site language.

## Security (high level only)
BU 2.5.5 still has public AJAX handlers that were reported to the vendor (2026-12). On a BU shop: keep BU on its newest
version, keep unused modules off, mention it in an audit as "vendor informed, update when available". Never probe these
endpoints on a site.
