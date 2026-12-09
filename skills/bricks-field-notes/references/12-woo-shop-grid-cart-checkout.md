# 12 – Woo shop grid from a query loop, cart / checkout, shipping and tax (measured)

Measured on Bricks 2.4.6 + WooCommerce 11.3 (2026-12), demo shop with simple and variable products. Read
`bricks:bricks-woocommerce` first; v2 element details are in 05.

## Own shop grid instead of the Woo products element
- Template `wc_archive`. One condition can cover every archive kind: `{main:"archiveType", archiveType:["postType",
  "term"], archivePostTypes:["product"], archiveTerms:["product_cat::all", "product_tag::all", "product_brand::all"]}` –
  no separate row per archive type.
- Loop block: `query:{objectType:"post", is_archive_main_query:true, post_type:["product"], posts_per_page:<n>}`. The
  front end works with `is_archive_main_query` alone (Woo ordering / paging come from the main query), but **without
  `post_type` and `posts_per_page` the builder preview shows "Hello world" posts**. Add a `pagination` element.
- Do not put a `woocommerce-products` element on the same template – the list renders twice.
- Card: `image {useDynamicData:"{featured_image}", size:"woocommerce_single"}` with `link:"url"`,
  `url:{type:"external", url:"{post_url}"}`; name `{post_title:link}`; price `{woo_product_price}`; button
  `{woo_add_to_cart}` (variable products get a "Select options" link by themselves).
- Own `sizes`: `_attributes:[{name:"sizes", value:"…"}]` – Bricks' lazy-load moves it into `data-sizes`, it overrides
  the WP default, no duplicate attribute. Measured choice: the 300w file at ≥ 1440 px, 600w below (fine at 2× DPR).
- Fluid grid without breakpoints: `repeat(auto-fill, minmax(min(100%, calc(9.3% + 127px)), 1fr))`; container padding
  from the theme style.
- `{woo_add_to_cart}` overflows a narrow card (fixed width) – needs element CSS. The quantity field on loop cards comes
  from the global setting `woocommerceUseQtyInLoop`.
- Woo's native attribute filter URL (`?filter_<attribute>=<term>`) works with the main-query loop.
- `{woo_product_gtin}` prints `<span class="gtin">…</span>` (same pattern as SKU).

## Cart and checkout
- Classic templates: `wc_cart` = `woocommerce-cart-items` + `woocommerce-cart-collaterals`; `wc_form_checkout` =
  `woocommerce-checkout-customer-details` + `woocommerce-checkout-order-review`. No condition needed; Bricks takes the
  **first published** template of the type.
- **Switch the Woo cart / checkout page content to the classic shortcodes** (`[woocommerce_cart]`,
  `[woocommerce_checkout]`). With block content the Woo block JS / i18n still loads although the Bricks template renders:
  cart page 335 KB → 120 KB after the switch.
- v2 cart / checkout (05) is the page's own Bricks content; a published classic `wc_cart` / `wc_form_checkout` template
  overrides it – set the classic one to draft. (A theme style with "Entire website" condition is unrelated.)
- `woocommerce-notice` exists only with the setting `woocommerceUseBricksWooNotice` on (otherwise unknown element).
- Empty cart: the checkout redirects (302) to the cart – for tests add a product first (`?add-to-cart=<id>`, keep the
  cookie).
- v2 checkout fields are `woocommerce-form-field` elements. Two-column layout: flex-wrap + `calc(50% - gap/2)`; with a
  locale whose `form-row-first/last` pairs are not adjacent (e.g. Hungarian name order) set `_order` per field.
  Useful selectors: `.brx-shipping-options__option`, `.brx-payment-options__item`,
  `.select2-container .select2-selection`, `.woocommerce-form-login`.
- After putting a class on a v2 element, set its element-level preset styles (background, radius, margin) to `null` –
  otherwise they beat the class.
- Place-order button text: `woocommerce-checkout-place-order` → `buttonText`.
- Bank-transfer details on the thank-you page come from a Woo hook outside the template; gateway titles are Woo
  settings (translate there).

## Shipping and tax facts (WooCommerce, affects texts and badges)
- **Free shipping only when the whole cart is free:** flat rate `cost:0`, `no_class_cost:<price>`,
  `class_cost_<free class id>:0`, `type:"order"` (charge the most expensive class). Measured: free-only cart → 0, mixed
  cart → full price. Switch off a `free_shipping` method with a minimum amount, or mixed carts can become free.
- **Shop with gross prices: shipping costs are still entered net.** 1490 gross at 27 % VAT = `1173.2283`.
- There is no `{post_terms_product_shipping_class}`: Bricks offers `post_terms_*` only for `show_ui:true` taxonomies and
  Woo's shipping class is `show_ui:false`; there is no shipping-class element condition either. Needs a custom tag (08).
