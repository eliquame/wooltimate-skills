# Product recipes: test data and catalogue chores

**When:** filling a shop with demo / test products, a bulk sale with an end date, stock states for testing, grouped or
external products, ACF product fields, reviews, or marking discontinued products. The tool table and the value rules
(when a price or sale-date change needs a yes) are in the plugin guide `woocommerce` – read it first; below are the
shapes that worked and the traps.

## Pick existing products
`wooltimate/rest-wc-products` returns drafts and private products too: always add `"status": "publish"` when you pick
products for a page, a sale or a test.

## Images first
`media-upload-link` (title + alt) → send the file with the `curl` line of the answer (one-time, 5 minutes; keep the link
private). Several links can be asked for in one read batch; write calls are not batched – send them one by one.
From 1.3.0, on `careful`: a link with `attach_to` a published item goes through `wooltimate-write` and asks first; without
`attach_to` (or for a draft) it is a read call as before.

## Variable product in one call
`wooltimate-write` → `woo-product-full` with `"type": "variable"`:
- `attributes`: the ones that make variations `"variation": true`; information-only attributes (brand, energy class)
  `"variation": false`.
- `variations`: defaults for all (`regular_price`, `stock_quantity`); `variations.items[]` only for combinations that
  differ. An item's `attributes` may name only the variation attributes.
- A sold-out variation: `"stock_quantity": 0, "stock_status": "outofstock"`.
- Variations follow the attribute's **term order**, not the order you list them in – order the terms first.

## Sale with an end date (many products)
`woo-price-bulk-update` with `field: "sale_price"`, `operation: "percent_of_regular"`, `value: -25`, `decimals: 0`,
`date_on_sale_to: "YYYY-MM-DD 23:59"`; `dry_run` first and show before → after. One call = one undo. A single product's
own dates: `woo-product-fields-set {id, date_on_sale_from, date_on_sale_to}`.

## Stock states for testing
- Low stock: `woo-stock-update {id, stock_quantity: 1..3}` (switches stock management on).
- Sold out: `manage_stock: true, stock_quantity: 0, backorders: "no"`.
- On back-order: the same with `backorders: "notify"` → status `onbackorder`.

## Grouped / external products
`woo-product-full` with `"type": "grouped"` (`children: [ids]`; no price or stock) or `"external"` (`product_url` – an
accented address is stored encoded, `notes` says so; `button_text`; no stock): category, tags, image, gallery, SKU, GTIN
and SEO go in the same call. The older `woocommerce/product-create` (`product_type_alias: "grouped"` / `"affiliate"`)
takes no category, brand or image.
Many products, one category or tag: `content-terms-set` with `ids` (≤ 50; adds, `append: false` replaces; one undo).

## ACF fields on products
1. `acf-group-update` (destroy gateway: preview + the person's yes) with your own **stable keys** (`group_…`,
   `field_…`) – the Bricks tag name `{acf_<name>}` is then known in advance.
2. Plain values: `acf-value-update {object, values: {field_key: value}}`; the same fields on many products:
   `acf-values-bulk {items: [{post_id, field, value}]}` (≤ 50; one bad item → nothing written, all named; `dry_run`).
3. Repeater rows: `acf-rows-add {object, field: "field_…", rows: [{values: {sub_name: "…"}}]}` (`acf-value-update` does
   not write repeaters).

## Reviews for a demo
`woo-review-create`: up to 20 per call, average rating updates at once (check `average_rating`, `rating_count` with
`rest-wc-products`). On a live site they are created pending – an administrator publishes them.

## "Discontinued" as a state
WooCommerce has no discontinued status. A product tag does the job:
1. `term-create` on `product_tag` (e.g. "Discontinued") → `content-terms-set` on the products.
2. Show them: a `filter-checkbox` with the `product_tag` source on the shop, or a separate page whose loop has
   `tax_query: ["product_tag::<term id>"]`.
3. Audit: `woo-report-catalog-gaps` with `missing: ["discontinued_in_stock"]` and
   `discontinued_marker: {"taxonomy": "product_tag", "term": "<slug>"}` lists discontinued products still in stock.
