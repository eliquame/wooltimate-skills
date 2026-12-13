# Shipping plugins and the Google product feed

**When to read:** a shop uses Table Rate, Hungarian Pickup Points, Extra Shipping Rates or WooCommerce Google Product
Feed, a zone has to be built in one go, or a shipping price must be checked as a customer sees it. Generic zone traps
(order, regions, free-shipping minimum): `references/14-woocommerce-store-traps.md`. Hungarian shop rules: `18`.
Measured: Table Rate 3.7, Hungarian Pickup Points 4.3, Extra Shipping Rates 1.4, Google Product Feed 12.3, on 1.2.1;
the 1.2.2 tools below (`woo-tablerate-rows-set`, `woo-shipping-quote`, plugin tables) in the plugin's own tests.

## A zone with five methods in one call
```json
{"tool":"wooltimate/woo-shipping-zone-create","input":{"name":"Hungary","regions":[{"type":"country","code":"HU"}],
 "methods":[{"method_id":"flat_rate","settings":{"title":"Courier","cost":"1990","tax_status":"none"}},
  {"method_id":"free_shipping","settings":{"title":"Free shipping","requires":"min_amount","min_amount":"20000"}},
  {"method_id":"table_rate","settings":{"title":"By weight"}},
  {"method_id":"vp_pont","settings":{"title":"Parcel point"}},
  {"method_id":"vp_shipping_rate","settings":{"title":"Extra rates"}}]}}
```
Answer: zone id and `instance_ids` (in order), one undo. The key is **`regions`** (`locations` -> `invalid_input`).
`woo-shipping-method-add` adds one method to an existing zone (`zone_id` is an integer). `settings` values are strings,
numbers, booleans or string lists; as of 1.2.2 a plugin's own table field (Extra Shipping Rates `pricing`) also takes
its JSON row list – checked by the plugin's validator, an unknown condition is refused.

## What can be written per plugin
| Plugin (`method_id`) | Through the tools (1.2.2) | Not through the tools (As of 1.2.2) |
|---|---|---|
| Table Rate (`table_rate`) | settings: `woo-shipping-method-update {"instance_id":3,"settings":{"calculation_type":"","order_handling_fee":"0","max_shipping_cost":"9990"}}`; **rows**: `woo-tablerate-rows` (read) and `woo-tablerate-rows-set {"instance_id":3,"rows":[{"condition":"weight","min":"0","max":"1","cost":"1490"},{"condition":"weight","min":"1","max":"10","cost":"2490"}]}` – the whole list, undoable; `shipping_class` = class id, `""` any | – |
| Hungarian Pickup Points (`vp_pont`) | `title` on the method; price rules and providers: `described-value-set {"plugin":"hungarian-pickup-points","field":"vp_woo_pont_pricing","value":[{"cost":"1290","providers":["foxpost_foxpost","gls_shop"]}]}` and `field:"vp_woo_pont_enabled_providers"` (provider ids are checked: `foxpost` is wrong, `foxpost_foxpost` right) | downloading the point lists (the plugin does it) |
| Extra Shipping Rates (`vp_shipping_rate`) | `woo-shipping-method-update {"instance_id":5,"settings":{"pricing":[{"cost":"990","conditions":[{"category":"cart_total","comparison":"less","value":"20000"}]},{"cost":"0","conditions":[{"category":"cart_total","comparison":"greater_or_equal","value":"20000"}]}]}}` (`logic` and / or; `weight_based` + `weight_ranges`) | – |

Read the result with `woo-shipping-rates {"zone_id":1}` (rules as stored) and **check the price with
`woo-shipping-quote`** (below).

## Check the real price
`woo-shipping-quote {"items":[{"product_id":25,"quantity":1}],"destination":{"country":"HU","postcode":"1051"}}` –
WooCommerce's own calculation on a cart built in memory (nothing saved, no cookie, no add-to-cart event): per package the
offered rates (`method_id`, `cost`, `tax`), subtotal, weight, and `notes` on why a method of the zone gave nothing (free
shipping minimum not met; pickup point hidden: no enabled provider / unknown provider id / no price rule). Computed as
the calling user. Measured in the tests: Table Rate 0.4 kg -> 1490, 4 kg -> 2490; Extra Rates 990 below 20 000, 0 from.

The same through the Store API (read-only), when a real browser cart is needed:
1. `GET /wp-json/wc/store/v1/cart` – keep the `Nonce` and `Cart-Token` response headers and send them on every call.
2. `POST /cart/add-item {"id":25,"quantity":10}`.
3. `POST /cart/update-customer` with `shipping_address` and `billing_address` (country `HU`, **`state` required**, e.g.
   `BU`, `PE` – otherwise `rest_invalid_param`; plus postcode, city, names, `email` in billing).
4. Read `shipping_rates[0].shipping_rates[]`. Amounts are in the smallest currency unit (`299000` = 2 990).
Measured pattern: light cart -> flat 1 990 + Table Rate band 1 490; heavy cart over the free-shipping minimum -> free
shipping 0 and a higher Table Rate band; products **without weight** fall into the lowest band, so set `weight` first
(`woo-product-fields-set {"id":25,"weight":"0.4"}`). The parcel-point method is removed from the rates when no enabled
provider has a matching price rule (the lab's rule used the unknown id `foxpost`); with a valid rule its price shows once a
point is picked at checkout (not measured).

## Plugin traps
- Activating Hungarian Pickup Points from the command line redirects and aborts the rest of the command: activate it
  alone.
- It can log database errors ("Duplicate column name 'carrier'") on admin-ajax requests – a vendor message, not caused by
  Wooltimate AI.

## Google Product Feed (Ademti)
| Need | How |
|---|---|
| GTIN | `woo-product-create {"…","gtin":"…"}` or `woo-gtin-set` – the feed's `gtin` field reads it |
| Brand, Google category, condition, exclude | product meta `_woocommerce_gpf_data` (1.2.2): `meta-get` shows it, `meta-update {"id":25,"key":"_woocommerce_gpf_data","value":{"brand":"Acme","google_product_category":"…","condition":"new"}}` – the whole set; empty values are dropped; `exclude_product` only as `true` (any stored value, even "no", leaves the product out of the feed) |
| Store-wide fields and defaults | `described-value-set {"plugin":"google-product-feed","field":"woocommerce_gpf_config.product_fields","value":{"brand":"on","gtin":"on"}}`; `….product_defaults` (values), `….include_variations` (`on` / ``) |
| Feeds and URL | `described-value-set {"plugin":"google-product-feed","field":"woocommerce_gpf_feed_configs","value":{"labgoogle":{"type":"google","name":"Google"}}}` (the whole list); the URL is `/woocommerce_gpf/<id>/` (without the trailing slash a 301). A site without a feed configuration answers with an almost empty 22-byte body |
The feed output (RSS with `g:` fields; per variation `g:id`, `g:item_group_id`, `g:variant_option`, `g:price`,
`g:availability`) is verified by fetching it. Set the shop **currency** before reading the feed – `g:price` carries the
store currency code. A product is left out when: it is not simple / variable (grouped, external, bundles), its catalogue
visibility is hidden, `exclude_product` holds any value, it has no price, or the feed's category filter / limit excludes
it (variations: with `include_variations`, each variation separately). Count items against the catalogue every time.
