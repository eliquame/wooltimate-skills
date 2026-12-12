# Shipping plugins and the Google product feed

**When to read:** a shop uses Table Rate, Hungarian Pickup Points, Extra Shipping Rates or WooCommerce Google Product
Feed, a zone has to be built in one go, or a shipping price must be checked as a customer sees it. Generic zone traps
(order, regions, free-shipping minimum): `references/14-woocommerce-store-traps.md`. Hungarian shop rules: `18`.
Measured: Table Rate 3.7, Hungarian Pickup Points 4.3, Extra Shipping Rates 1.4, Google Product Feed 12.3, on 1.2.1.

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
`woo-shipping-method-add` adds one method to an existing zone (`zone_id` is an integer). `settings` values may only be
strings, numbers, booleans or string lists (an array of objects -> `invalid_input` "is not of type string").

## What can be written per plugin
| Plugin (`method_id`) | Through the tools | Not through the tools (As of 1.2.1) |
|---|---|---|
| Table Rate (`table_rate`) | `woo-shipping-method-update {"instance_id":3,"settings":{"calculation_type":"","order_handling_fee":"0","max_shipping_cost":"9990"}}` (also `title`, `tax_status`, `min_cost`, `max_cost`, `handling_fee`) | the rate rows (condition weight / price / items, min, max, cost, label) – the owner enters them in the method's screen |
| Hungarian Pickup Points (`vp_pont`) | `title` only (`cost` -> `wooltimate_bad_setting`) | price rules and carriers: set in the plugin's settings; stored in its own options, so `woo-shipping-zones` shows an empty cost |
| Extra Shipping Rates (`vp_shipping_rate`) | `{"instance_id":5,"settings":{"cost":"990"}}` (base cost) | the condition rules (cart total, weight, quantity, volume, user role … with `less`, `greater`, `equal` …) |

Tell the person which part they must enter in wp-admin, with the numbers ready (a small table). Read the result with
`woo-shipping-rates {"zone_id":1}`: methods and settings; rate rows of Table Rate are "not read"; Pickup Points and Extra
Rates rule tables are shown as stored. It does **not** compute a cart price.

## Check the real price (Store API, read-only)
1. `GET /wp-json/wc/store/v1/cart` – keep the `Nonce` and `Cart-Token` response headers and send them on every call.
2. `POST /cart/add-item {"id":25,"quantity":10}`.
3. `POST /cart/update-customer` with `shipping_address` and `billing_address` (country `HU`, **`state` required**, e.g.
   `BU`, `PE` – otherwise `rest_invalid_param`; plus postcode, city, names, `email` in billing).
4. Read `shipping_rates[0].shipping_rates[]`. Amounts are in the smallest currency unit (`299000` = 2 990).
Measured pattern: light cart -> flat 1 990 + Table Rate band 1 490; heavy cart over the free-shipping minimum -> free
shipping 0 and a higher Table Rate band; products **without weight** fall into the lowest band, so set `weight` first
(`woo-product-fields-set {"id":25,"weight":"0.4"}`). The parcel-point method gave no price in a Store API cart: it needs
the parcel-point picker at checkout (not measured).

## Plugin traps
- Activating Hungarian Pickup Points from the command line redirects and aborts the rest of the command: activate it
  alone.
- It can log database errors ("Duplicate column name 'carrier'") on admin-ajax requests – a vendor message, not caused by
  Wooltimate.

## Google Product Feed (Ademti)
| Need | How |
|---|---|
| GTIN | `woo-product-create {"…","gtin":"…"}` or `woo-gtin-set` – the feed's `gtin` field reads it |
| Brand, Google category, condition, exclude | product meta `_woocommerce_gpf_data`: **not readable or writable through the tools** (`meta-get` hides it; `meta-update` refuses `_` keys and object values). Tell the person to fill the plugin's box on the product, or use its bulk screen |
| Feeds and URL | feeds are configured in the plugin; the URL is `/woocommerce_gpf/<id>/` (without the trailing slash a 301). A site without a feed configuration answers with an almost empty 22-byte body |
The feed output (RSS with `g:` fields; per variation `g:id`, `g:item_group_id`, `g:variant_option`, `g:price`,
`g:availability`) is verified by fetching it. Set the shop **currency** before reading the feed – `g:price` carries the
store currency code. In one measurement only 6 of 16 expected items appeared (one variable product; the simple products
and a second variable product were missing) and the cause was not found – count items against the catalogue every time.
