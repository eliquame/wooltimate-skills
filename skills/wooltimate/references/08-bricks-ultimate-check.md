# "Is every Bricks Ultimate feature on?" – measure, do not assume

**When:** the person asks whether Bricks Ultimate (BU) is fully set up, or a BU element shows nothing. The element keys,
loops and recipes are in the plugin guide `bricks-ultimate` – read it first.

## Measure
1. `wooltimate-read` → `bu-settings-get`: the switched-on BU elements, BU WooCommerce elements and module switches
   (e.g. `ultimate_query` – without it a BU wishlist / compare loop is empty). The licence is not shown.
2. Look at BU's version (`diag-snapshot {"sections": ["plugins"]}`): below 2.5.5 the `{bu_cust_order_*}` /
   `{bu_cust_billing_*}` tags could show another customer's data – say so, and search the public templates for them.
3. Report what is off and what each missing switch breaks. Switching on is `bu-settings-set` – a write: preview, one
   plain `intent` sentence, and only what the person asked for (each module adds front-end weight).

## Silent failures (no error, no notice)
| You see | Likely cause | Do |
|---|---|---|
| Wishlist / compare buttons and counters print, clicks do nothing (HTTP 400 in the browser) | no valid BU licence | tell the person; nothing to fix through the MCP |
| `bu-atcomp`, `bu-swatches-loop` render nothing inside a native product loop | missing prerequisite (licence, module, attribute swatch type) | check settings and the attribute's swatch type (`wooltimate/bricks-swatch-set`) |
| `bu-buy-now` empty on variable products; on simple ones the link only works after JS loads | element design | use the add-to-cart element for variable products |
| `bu-purchase-activity`, `bu-back-in-stock` empty on a normal page | they need a product context | place them on a product template |
| PHP fatal / warning on a page with BU badges in a loop | a control whose default was never saved (e.g. `bu-new-badge` `days`) | always send the visible controls with explicit values (`{"days": 30}`) – an element created through the API does not get the builder's defaults |

## Verify
`preview-render` leaves every `bu-*` element out. Count them in the published page's HTML (`diag-page-weight` with
`classes: ["brxe-bu-…"]`) or check data with a native heading holding a BU tag (guide `bricks-ultimate#tags`).
