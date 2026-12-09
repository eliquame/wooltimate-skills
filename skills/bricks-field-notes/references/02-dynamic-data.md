# 02 – Dynamic data (measured)

Measured on Bricks 2.4.6 with ACF PRO 6.8 and WooCommerce 11.3, as a logged-out visitor, ~370 registered tags run in
post, product, term, user and loop contexts (2026-12). Tag catalogue: `bricks:bricks-dynamic-data`.

## `:raw` prints the tag literally (docs disagree)
- Since Bricks 2.1, any tag with `:raw` is returned as the **literal tag** (as HTML entities `&#123;…&#125;`, nested tags
  too) – in text, attributes and conditions alike.
- The official skill describes `:raw` as "no processing", and Academy examples still use it
  (`{query_loop_index:raw @start-at:1}`, `{query_results_count:id:raw}`, `{format_date:raw …}`,
  `{acf_get_row_layout:raw}`). Written that way they print the tag. **Drop `:raw`.** Working forms:
  `{format_date @date:'{acf_date}' @from:'Ymd' @to:'Y. F j.'}`, `{query_loop_index @start-at:1}`.
- `@pad:N` pads to a **total width** of N (`@pad:2` → `00`, `01`), not "N extra zeros" as documented.
- Unknown tags that look like tags (`{no_such_tag}`) stay literal in the output (the docs say they are emptied).

## Context table – what a tag resolves against
| Where the tag sits | Post tags resolve to | Other tags |
|---|---|---|
| Page / post content | that page | – |
| Single template (product, post) | the displayed item | ACF / Woo of the displayed item |
| Section template inserted or referenced | the host page | – |
| Post loop | the loop item | – |
| Term loop | the host page | `term_*` and term ACF fields → the term (no `:term` modifier needed) |
| User loop | the host page | `wp_user_*` → the user |
| ACF repeater / flexible loop | the host post | `{acf_<repeater>_<sub>}` → the row |
| ACF relationship / post-object loop | the related post – **drafts included for visitors** | – |
| Component (definition, text property, slot) | host / current loop item | – |
| Gutenberg component block | the post containing the block | – |
| Plain Gutenberg content | not parsed | – |

- `{query_results_count}` inside a loop is the total found, not the per-page count.
- Outside a media loop `{image_id}` / `{image_title}` fall back to the current post.
- `{site_title:link}` links to the current post, not the home page; use `<a href="{site_url}">{site_title}</a>`.
- `{term_count}` counts published items only.

## Privacy
- **ACF relationship / post-object loops print draft, pending and private posts to logged-out visitors** (title, price,
  `?p=` link). Reproduced on a clean 2.4.6. Workaround (tested): filter `acf/format_value/type=relationship` and
  `…/type=post_object` to keep only `publish` items for non-editors on the frontend; the Bricks ACF loop uses the
  formatted value. Or bind only published items.
- `{author_email}` / `{author_website}` are empty for visitors, but `{wp_user_email}` in a user loop prints the e-mail
  to anyone. Do not put user e-mail tags in public user loops.
- `wpField: post_author` in a query filter prints author display names publicly.
- Bricks Ultimate order tags leak other customers' data: see skill `bricks-ultimate`.

## Dates
- A date-only value converted to a timestamp (ACF date `:timestamp`, `format_date … @to:'timestamp'`) gets the
  **current time of day**. Comparisons on the same day depend on run time. Compare as `Ymd` numbers instead.
- An ACF date picker without a modifier outputs the field's **return** format (e.g. `20261224`), not the display
  format. Always add a format modifier (`{acf_x:Y-m-d}`).

## ACF output by field type (no modifier → useful modifier)
| Field | Default text output | Useful form |
|---|---|---|
| true/false | localised label ("True") | `:value` → 1 / 0 (use in conditions) |
| select / checkbox (array return) | labels, comma separated | `:value` → stored values |
| image / gallery | attachment title | `:value` id, `:url`, `:image`, size slug; gallery element `items:{useDynamicData:"{acf_x}"}` |
| link (array) | URL | `:array_value|title`, `:link`; as link control `{type:"meta", useDynamicData:"{acf_x}"}` – **target is not applied** |
| relationship / user / taxonomy | id / login / linked term name | `:value` → ids; or use as query loop |
| group | – | `{acf_<group>_<sub>}` |
| repeater | row count | use as query loop |
| flexible content | – | loop; per layout a block with condition `{acf_get_row_layout} == <layout>` (no `:raw`) |
| wysiwyg | HTML kept | `:plain`, `:format:N` |
| colour picker | value | `_background:{color:{raw:"{acf_x}"}}` works (also per term in term loops) |

- Options-page fields use the same tag form (`{acf_<name>}`), no option prefix.
- The loop-type list offers **every** ACF repeater / relationship / flexible field as `acf_<name>`, regardless of the
  field group's location. A loop on a post type where the field group does not apply returns 0 without an error –
  check the group location first.
- Dynamic link control: `{type:"meta", useDynamicData:"{post_url}"}`. There is no `type:"dynamic"`.

## Sanitising, fallbacks, echo
- Text output goes through `wp_kses_post` (`<b>` kept, scripts stripped); `@sanitize:false` disables it.
  `@sanitize:sanitize_email` and `@fallback:'…'` work as documented; `@fallback` accepts nested tags.
- Built-in modifiers and `@fallback` do not apply to custom tags registered with the 3-filter method (see 08).
- `{echo:fn}` outputs nothing unless `fn` is returned by `bricks/code/echo_function_names`. With it, single-quoted
  arguments and nested tags work; functions are not multibyte-aware (`strtoupper` on accented text).
- `bricks_render_dynamic_data( $tag, $post_id, 'image' )` fatals (array passed to a string function). For image / link
  context use `\Bricks\Integrations\Dynamic_Data\Providers::render_tag( $tag, $post_id, 'image' )`.

## Cart and order context
- Free-shipping tags (`{woo_free_shipping_*}`) define `WOOCOMMERCE_CART` on non-cart pages: every `is_cart()` check
  **after** them in the same request returns true (Bricks conditions, add-ons, Woo scripts). Place them after
  cart-dependent elements, or condition on the page id instead of "is cart".
- `{woo_cart_shipping_total_amount}` may say "Free" while shipping is charged; use the cart totals element.
- Bricks `{woo_order_*}` tags resolve on `view-order` / `order-received` only with the matching order key (safe).
