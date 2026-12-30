# WooCommerce store traps (measured, not in the guide)

**When to read:** before changing shipping, tax, store settings, refunds, coupons or imports on a shop, or before
answering "why does the shop do X". The tool table and the value rules (which price / shipping change needs a yes) are in
the plugin guide `woocommerce` – read that first; levels and approvals: `references/10-levels-approvals-refusals.md`.
Measured on WooCommerce 11.3.x unless stated otherwise.

## Shipping methods and zones
| Symptom | Cause | Do |
|---|---|---|
| A new / changed shipping method answers "ok", but customers get free shipping or the default cost | WooCommerce's own method writer (`update_fields()`, the code behind its zone screen and `wc/v3`) **returns** an error on an invalid setting instead of raising it; a caller that ignores it leaves the method on with its defaults | Wooltimate AI validates first and answers the error (1.1.x). Still read the method back after every shipping write: cost, `requires`, minimum amount, `enabled` |
| Free shipping for everybody although a minimum was meant | `requires: min_amount` / `either` with an empty, missing or 0 minimum = no condition | always send the amount; check with `woo-shipping-zones` |
| A cost like `1990*0` or `[qty]*…` | WooCommerce cost formulas are text, not numbers – a "0" may be hidden in a formula | show the formula to the person; do not claim a price you did not compute |
| Renaming / reordering zones changed what customers pay | WooCommerce takes the **first** matching zone by order, then id; a zone **without regions matches every country**; postcode rules narrow (`10*`, ranges `1000...1999`); nothing matched = "Locations not covered" | treat zone order, regions and postcodes as money, not as a label – Wooltimate AI compares the cheapest cost before / after and asks for a yes when customers would pay less (disabled methods count; local pickup is not "cheapest") |
| A plugin's pickup-point / parcel-locker price is not in `woo-shipping-zones` | many carrier plugins keep their price in their own options; the zone shows an empty or fallback cost | read the plugin's settings (`diag-plugin-settings`) and say where the price lives |
| "How is the shipping price computed?" (formula, per-class cost, rate-table rows) | `woo-shipping-zones` shows methods, not rules | `woo-shipping-rates` (read; `zone_id` / `instance_id` narrow it): the cost formula, cost per shipping class, free-shipping minimum, and the rule rows of known rate-table plugins (Extra Shipping Rates, Hungarian Pickup Points) as stored |
| Two plugins hide the other methods when free shipping applies | both filter `woocommerce_package_rates` | `diag-hooks {"hook": "woocommerce_package_rates"}`; tell the person which ones run |

## Time zone and dates
- Sale dates are read and written in the **site's time zone** (`woo-product-get` gives an offset, e.g.
  `…T23:59:59+01:00`); a bare `YYYY-MM-DD` end means 23:59:59 that day. Compare with `wooltimate-context` before you
  tell a person "the sale ends at…". Time filters of the undo chain: `references/11` (tool traps).
- A sale price without an end date is the most common silent mistake of a "short sale" – always set
  `date_on_sale_to`. An ended sale keeps its price stored; moving the dates can put it live again (value rule).

## Orders, refunds, e-mails
- `payment.paid: true` comes from the order **status** (`is_paid()`), so a cash-on-delivery order in processing reads
  "paid" while `dates.paid` is `null`. Say "status counts as paid", not "the money arrived".
- WooCommerce's REST `refunds` endpoint refunds through the gateway by default (`api_refund: true`);
  `woo-refund-create` defaults to `refund_payment: false` (only records it). Ask which one the person means.
- A full refund is "the rest rounded to the shop's decimals" (HUF: 0 decimals; an order in another currency: that
  currency's decimals) – preview, yes and run show the same number.
- E-mail hold covers e-mails sent **during** the agent's call. Not held: e-mails of a status change the person asked for
  (the preview names them), e-mails a cron job or queue sends later, and any mail when another plugin replaces
  `wp_mail()` – then the preview says e-mails may go out. Read that warning before a refund or status change.
- Order-workflow plugins that send **delayed** mails (review request, "how was it") queue them in Action Scheduler; the
  mail goes out later from cron, outside any hold. Never move a real order into a status that triggers such a queue "to
  test it".
- `view_woocommerce_reports` gates Analytics, `wc/v3/reports` and the report tools; other plugins may tie their own
  reports to it. Missing right = say so; do not look for another route.

## HPOS
- With HPOS on, orders live in WooCommerce's own tables; `get_post_meta()` / post-meta queries on orders read nothing or
  stale placeholder rows (sync on). Use the order tools / CRUD, never post meta, to judge an order.
- A plugin that does not declare HPOS compatibility is incompatible while HPOS is on: `diag-wc-features`.
  Admin list columns added through post hooks silently disappear under HPOS.

## Customers, guests, reports
- A guest order has `customer_id 0`; the customer list (role "customer") does not show guests. "Who spent most" =
  `woo-report-top-customers` (guests grouped by e-mail, shown anonymised).
- Order lines of deleted products have `product_id: 0` – count them as "deleted product", not as an error.
- An empty 30-day report on a **copy** of a shop usually means the copy stops at its export date: check the last order
  date and move the window. Custom order statuses are left out of the default status filter.
- Top sellers rows carry no stock – read stock separately.
- Category counts can differ between `term-list` and the shop: a filter plugin may filter term queries; `term-get` is
  the authority.

## Prices and coupons
- Prices are strings; a variable product's own price is empty – variations carry price and stock, the parent shows a
  cached range (`wc_var_prices`). Write the variation, then re-read the parent.
- A duplicate SKU passes a `dry_run` and fails on the real call; a sale price ≥ regular is refused
  (`wooltimate_bad_price`); a coupon with min > max is refused (`wooltimate_bad_coupon`).
- A coupon expiry in the past is accepted – check the date yourself; a percentage above 100 is refused.
- Two products with the same name: identify by id / SKU first, never write "the first match".
- Making a hidden / draft variation live with a deep sale price is a price fact (needs a yes).

## Settings and data that read wrong
Measured on WooCommerce 11.2 – 11.4.
- **Shipping tax is 0 although the method is taxable:** the tax rate row's "Shipping" box is off
  (`tax_rate_shipping = 0`). Check: shipping tax on recent orders with a shipping cost. Fix the box **and** the shipping
  cost together – the cost is stored net even with gross prices, so the box alone raises it by the tax rate. On a live
  shop this is the accountant's decision: report, do not switch.
- **A coupon plugin keeps the real rules in its own meta.** With a coupon extension (payment / shipping method,
  role, auto-apply, store credit as an own coupon type) the base fields can show "0 fixed cart, no restrictions". Read the coupon's meta before you describe or change it.
- **Local pickup twice in the block checkout:** the zone's old `local_pickup` method and the block checkout's pickup
  locations (`pickup_location`) both show. After switching to the block checkout, switch the zone's old method off.
- **Custom stock status on variations does not reach the parent:** the parent is synced to `instock` (any child is),
  else `onbackorder`, else `outofstock` – so all variations "coming soon" make the parent "out of stock" in lists, feeds
  and filters. Use a custom status on simple products / the parent only.
- **A custom initial order status** (a payment method set to start at e.g. "awaiting check") reduces no stock and sends
  no new-order mail – WooCommerce does both only on `on-hold` / `processing`.
- **Deleting a test order lowers `total_sales` by itself** – do not subtract the sales again.
- **E-mails since WooCommerce 11.2:** the experimental abandoned-cart e-mail is gone (needs a plugin); 11.3 has native
  back-in-stock notifications and the review-request e-mail. The stock-notification form does not show in the
  Add to Cart with Options block. With "deferred emails" on, the mail is sent by a second Action Scheduler job – run
  that too when testing.

## WooCommerce's own abilities (`woocommerce/*`)
- Only a handful exist (products query / create / update / delete, orders query, order notes, order status). The
  product writer has **no image download, no category, no weight / dimensions, no variations**; an image URL is not
  fetched. Use `woo-product-full` / `woo-product-images-set` (media uploaded first).
- `woocommerce/product-create` silently drops a sale price ≥ regular: read `verified` / `mismatches`.
- Their shared `extensions` input runs other plugins' field callbacks with unknown effect – on a draft-level connection a
  call with `extensions` cannot be approved; leave `extensions` out unless the person names the plugin field.
- `woo-product-full` makes simple, variable, grouped (`children`) and external (`product_url`) products (plugin 1.2.0+;
  earlier: simple and variable only – then `woocommerce/product-create` with `product_type_alias`, terms and images
  separately; recipe: `references/07-product-recipes.md`).

## Store-setting writers
- `woo-settings-update` is store-wide; one wrong key in a vendor settings call fails the whole batch – send small,
  previewed batches and keep the before values from the preview.
- Currency, taxes on / off, gross prices, decimals, a tax rate 27 → 0, shipping cost to 0 are value-changing (yes needed,
  even though undoable). Hungarian values: `references/18-hungarian-eu-webshop.md`.
- "Coming soon" mode with "store pages only" masks just the shop pages – a "shop is empty" report may be that mode.
- Outdated theme overrides of WooCommerce templates break pages after an update: `diag-wc-status {"sections":
  ["templates"]}`; overridden e-mail templates age the same way.

## Imports raise the risk class
- Every WP All Import run through Wooltimate AI is high risk (preview + yes; on a live site an approval). The preview names
  the value groups it writes (price, sale price, sale dates, stock) and warns when items missing from the file would be
  changed or deleted – that part has **no undo**; images it downloads stay in the media library.
- An import set up in wp-admin that updates more than it maps, or uses PHP in a field, is not run here: copy it or the
  person runs it in wp-admin.
- If products are kept by a recurring import, a manual / AI edit is overwritten on the next run – check whether the item
  came from an import before editing it.

## Reviews, attribute groups (1.2.1)
- **Fixing a review or comment text:** `comment-update {"id", "content", "author"?}` (write, `dry_run` shows old and new
  side by side, undoable). It replaces the whole text, WordPress filters the HTML by your role; status, date and a
  review's star rating stay. A visible comment on a published item is a public change – quote the new text to the
  person first; personal data in it is masked in the preview.
- **Specification-table groups** (plugin "WooCommerce Group Attributes"): `woo-attribute-groups {"search"?, "per_page"?,
  "page"?}` (read) lists each group's title, order, status, its attributes and the product categories it is bound to.
  The attributes themselves: `woo-attribute-list`.
- **"Reviews from verified owners only" and guest buyers.** With that switch a guest buyer cannot review at all – the
  product page asks for a login. WooCommerce 11.4's way: the feature "Customer review request (beta)" plus its e-mail,
  whose per-order link (`/review-order/{id}/?key=…`) is the permission; for an order with an account a login is needed
  too; only completed orders, only their products. Traps: such a review shows the full billing name and is published at
  once (the "approved author before" rule does not apply); the page empties `the_title`, so a Breadcrumbs block shows
  "(no title)"; the page is indexable; it has no translation in some languages. A review written there carries the order
  in comment meta `_review_order_id`. Read the state with `woo-settings-get` (reviews) and `woo-emails-list`.

## Closing old orders, parcel tracking (1.2.11)
- Closing orders afterwards: `woo-order-status-set` – no e-mail, no stock change by default. Give `date_completed` (and
  `date_paid`) in **site time** (`"2025-05-09 11:49"`), else WooCommerce stamps today. Check the answer: `emails_sent: false`
  and the date read back. Several orders: `woo-order-status-bulk-set` (plugin 1.2.15; up to 200, one yes, one undo);
  older plugin: one `{"calls": [...]}` batch (at most 10) – never one call per order. With customer e-mails use
  `woocommerce/order-update-status` instead.
- Parcel tracking (`woo-order-parcels`, `woo-order-get` `parcel`): only `delivered` (with `delivered_at`) proves delivery.
  "Not delivered", `stale` (no update for 14+ days) or `no_data` is **not** a proof of anything – say so, do not close or
  refund on it. A cash-on-delivery payout is not a return.
- Order notes (`woocommerce/order-notes-query`): WooCommerce's own times are right; notes a shipping / tracking plugin wrote can
  be two hours off (UTC labelled as site time) – compare with `woo-order-get` `dates` before you quote a note's time.
- A parcel with `sync_stopped: true`: the tracking plugin stopped updating it – the stored stage may be old. Ask before
  `woo-order-parcels-refresh` (the plugin then calls the carrier), and read again afterwards.

## Old open orders and a carrier's export
When the shop's orders stayed open and the carrier gives a file of delivered / returned parcels (read only until the
person approves the list):
1. Pair by the order number in the sender's reference field, where the parcel has it.
2. Otherwise: cash-on-delivery amount = order total, sent within 14 days after the order, and unique **both ways**
   among all orders, closed and cancelled ones too. Several candidates: the town decides. Prepaid parcels: date, town
   and product code together. Then compare the recipient name and the shipping method; set the differing ones aside.
3. Try the rule first on parcels that do carry the order number; report the count of right and wrong pairs.
4. Skip parcels of another shop on the same carrier account (their reference has another prefix).
5. Show the person the list in groups by certainty. Close with `woo-order-status-bulk-set`: `date_completed` = the
   carrier's final status date; returned parcels get their own status. What has no parcel row stays open (personal
   pick-up, never sent, a missing export month) – not proof of anything.

## Products, variations and orders: traps in own code and checks
- A variation without its own SKU: `get_sku()` returns the parent's – match or export with `get_sku( 'edit' )`.
- Attribute terms ordered by `name_num`: equal values come in random order from load to load; use custom ordering.
- **A password does not keep a product secret:** WooCommerce's own Store API and the data embedded in the product page
  still give its attributes and GTIN, and on block themes some product blocks render on the password screen. A secret
  product is a draft. `woo-product-guest-view` shows per place what a visitor gets (`leaks`).
- `$product->get_meta()` inside a product list costs one query per product; `get_post_meta()` reads the cache the loop
  already loaded.
- Code that must read an order's lines when it is deleted for good: `woocommerce_before_delete_order` with a priority
  **below 10** – at 10 WooCommerce has already removed the lines.
- `wc_format_decimal()` keeps only the number characters, so a shipping cost formula (`10 + 5`,
  `[fee percent="10"]`) becomes another number: never print a cost setting through it.
- Hiding products from lists in code: hidden from lists is still open by address and API (the product's reviews are in
  the comment feed); a `post__not_in` added to a query that has `post__in` does nothing (`references/26`); put an
  existing OR `tax_query` / `meta_query` inside AND before adding a condition; a mark on variations is found through
  `post_parent`. Check the result with `woo-product-guest-view`.
- **A variable product's own `get_price()` is the cheapest variation's.** Anything derived from a price band (a
  required warranty, a price-dependent badge) is wrong for the dearer variations on the product page; the cart is right,
  because it holds the variation. Work per variation; before a choice show a range. In lists compare
  `get_variation_price( 'min' )` / `( 'max' )` first and load the variations only when the band differs. A bundle's
  container price can be 0, which falls into the lowest band.
- **Copied attributes keep the "used for variations" flag.** Attributes of imported simple products often carry it;
  copied into a variable product, every attribute becomes a selector. Clear the flag on the ones that are only shown.
