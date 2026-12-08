# Elementor theme widgets – XTemos Hitek (`xts_*`) field names and traps

Measured on a Hitek 1.8.4 copy (Sony survey 18 / 18a, 2026-11-28) and checked against plugin 0.9.4 behaviour. The
plugin guide (`wooltimate-describe {"guide": "elementor"}`) has the general rules; this is the theme-specific table.
`elementor-outline` → `settable` is always the authority on the connected site; use this table to know what to expect.

## Field names (what the writer accepts)
| Widget | Writable | Not writable here (why) |
|---|---|---|
| `xts_title` | `title`, `subtitle`, `description` (HTML), `image` (Style tab, shown only with design = image) | colours, sizes, tag (style) |
| `xts_button` | `button_text`, `button_link` (string or `{url, is_external, nofollow}`) | `text` / `link` do not exist → `unknown_setting` |
| `xts_product_tabs` | `tabs_title`, `tabs_subtitle`, `tabs_description`, `tabs_items.N.item_title`, `heading_icon_image`; each tab's product source (plugin 1.0.0-rc.3): `tabs_items.N.product_source` / `include` / `taxonomies` / `items_per_page` – as for `xts_products` | `tabs_items.N.order` / `meta_key` (query) |
| `xts_image` | `image` (the alt becomes the image's own media-library alt), `custom_link` (Style tab, used only when click_action = custom_link) | `caption` (select), click action (select) |
| `xts_banner` | `title`, `subtitle`, `description`, `banner_link`, `button_text`, `button_link`, `image` (Content → Background) | background position / overlay (CSS) |
| `xts_infobox` | `title`, `subtitle`, `description`, `infobox_link`, `image` | – |
| `xts_video` | `play_button_label`, `video_youtube_url`, `video_image_overlay`, `button_text` (shown only in button mode) | – |
| `xts_working_hours` | `items.N.title` (day), `items.N.time`, `items.N.description` | – |
| `xts_table` | `heading_items.N.heading_cell_text`, `body_items.N.body_cell_text` | `*_content_type` (select; a "row" item has no text) |
| `xts_countdown_timer` | `date` (`"YYYY-MM-DD HH:MM"`, site time zone), `label` (Style tab) | label colour (style) |
| `xts_image_gallery` | `custom_links` (Style tab, one link per line) | the gallery itself |
| `xts_popup` | `button_text`, `button_link`, `image` (Style tab background) | `html_block_id` (block picker) |
| `xts_products` | its product source (plugin 1.0.0-rc.2): `product_source` (an option of the widget), `include` (product ids), `taxonomies` (product category / tag ids), `items_per_page` (whole number) – existing, readable ids only | `meta_key`, `sync_parent_id`, `different_sizes_position`, order (query) |
| `xts_blog`, `xts_html_block` | nothing of their own – the writer says "Nothing on this widget is written" | `html_block_id` (see `refs`) |

Repeater item titles come from the repeater's own title field: an empty tab title shows as `null`, never as the
"asc" of its order field. A long table is cut at 20 items in the page outline (`items_total`); ask with `element` for
all of it.

## Traps (measured)
1. **The banner text is in the picture.** The home page banners are an HTML block (`refs.html_block_id`, e.g. 6903)
   with four `xts_image` widgets – there is no text to change. Say so; offer an image swap or the editor.
2. **An HTML block shows in several places.** Read its outline: `used_by` lists the pages; tell the person before a change.
3. **Header and footer are not Elementor.** The header comes from the theme's header builder, the footer from classic
   widgets, the product page from the theme / WooCommerce templates. They are not in `elementor_library`;
   `theme-layout-sources {"id": …}` names the header (builder id, rows, menus, HTML blocks), footer, template and presets.
4. **Theme Builder templates in draft** (`conditions_active: false`) show nowhere through their conditions.
5. **Promotion templates use dynamic tags** (`dynamic`, `dynamic_keys`): change the promotion post or its custom
   field (`headline`, `small_print`, `promotion_start/finish`), not the template.
6. **Shortcodes.** The theme registers `xts_html_block`, `xts_social_buttons`, `xts_wishlist`, `xts_compare` late;
   until the shortcode check covers them, never type `[` into a text and keep existing shortcodes
   (`[promotion_small_print]`) exactly – removing one is not warned about yet.
7. **Image alt texts** are often file names (`alt_quality: "filename"` in `woo-product-get`); the child theme writes
   its own alt at render time (`alt_rendered_by`) – check the page.
8. **Style.** Colours, spacing, typography and custom CSS are written only when the site administrator switched on
   "Page builder style" (`wooltimate-context` → `builder_style`), then as a high-risk call with the person's yes.

## Calls for common requests
| Request | Calls |
|---|---|
| Change a Hitek button's text and link | outline → `elementor-element-update {"button_text", "button_link"}` (dry_run first) |
| Rename a product tab | outline (see `items.tabs_items`) → `{"tabs_items.0.item_title": "…"}` |
| Move a countdown's end | outline (`text_from: date`) → `{"date": "2026-12-12 23:59"}` |
| Change the home page banner | outline 17 → `refs.html_block_id` → outline of the block → image swap (`image`) or the editor |
| "Which template draws the header?" | `theme-layout-sources {"id": <page>}` → `answer` (header / footer / content in one call) |
| A new Hitek landing page | `elementor-draft-duplicate` of a page with the theme's look (or `elementor-draft-create`) → `elementor-widget-schema {"widget": "xts_title"}` → `elementor-element-insert` section by section |

## Inserting Hitek widgets (card 081)
`elementor-element-insert` inserts `xts_title`, `xts_button`, `xts_image`, `xts_banner`, `xts_infobox`,
`xts_products`, `xts_product_tabs`, `xts_image_gallery`, `xts_countdown_timer` and `xts_working_hours` with the
writable fields of the table above (`xts_button`: `button_text`, `button_link` – never `text` / `link`). A product
list comes with the theme's default query; its source (category, ids, count) is not set here. `xts_html_block`,
`xts_popup`, `xts_video` and the header builder are not inserted. Checked on stand-ins of the widgets (wp-env); the
Sony copy is the real test.
