---
name: bricks-field-notes
description: "Measured Bricks Builder 2.4 field notes: silent failures, vendor bugs and workarounds the official bricks:* skills lack (components, dynamic data, loops, query filters, styling, Woo v2, conditions, forms, custom code, performance, Wooltimate MCP). Use before building or debugging Bricks, or when output is empty, wrong or disappears."
---

# Bricks field notes (measured)

Adds to the official `bricks:*` skills, `bricks-development` and `bricks-academy-docs`; it does not repeat them. Read the
official skill for the data model, then the matching file here for what was measured and where it disagrees.

**Measured on:** Bricks 2.4.6 (lines marked "2.5" on Bricks 2.5), WooCommerce 11.3, WordPress 7.1, ACF PRO 6.8, Core Framework 2.1 (2026-12), clean test
site plus a copy of a real shop. When measurement and docs disagree, the file says so; trust the measurement for 2.4.x
and re-check after a Bricks upgrade (several hooks in the docs exist only from 2.5).

## Topic map

| Topic | File | Official skill to read first |
|---|---|---|
| Components, properties, slots, component blocks in Gutenberg | `references/01-components.md` | `bricks:bricks-components` |
| Dynamic tags, `:raw`, context, ACF output, privacy of tags | `references/02-dynamic-data.md` | `bricks:bricks-dynamic-data` |
| Query loops, global queries, query filters, URL format, pagination | `references/03-query-loops-and-filters.md` | `bricks:bricks-query-loops`, `bricks:bricks-query-filters` |
| Theme styles, global classes, palette variables, pseudo-classes, Core Framework | `references/04-styling-and-css.md` | `bricks:bricks-design-systems` |
| WooCommerce v2 (Cart / Checkout / Account v2, multistep, Dynamic Fragment) | `references/05-woocommerce-v2.md` | `bricks:bricks-woocommerce` |
| Templates, popups, element conditions, interactions | `references/06-templates-popups-conditions-interactions.md` | `bricks:bricks-templates-conditions`, `bricks:bricks-popups`, `bricks:bricks-interactions`, `bricks:bricks-element-conditions` |
| Form element | `references/07-forms.md` | `bricks:bricks-forms` |
| PHP / JS extensions: elements, providers, query types, actions, conditions | `references/08-developer-extending.md` | `bricks-development`, `bricks:bricks-custom-*` |
| Query counts, CSS weight, caching | `references/09-performance.md` | `bricks:bricks-performance` |
| All traps and vendor bugs in one table | `references/10-traps-and-vendor-bugs.md` | – |
| Working through the Wooltimate MCP (tool names, limits, admin-only tools) | `references/11-working-through-wooltimate-mcp.md` | – |
| Woo shop grid from a loop, classic cart / checkout, v2 checkout layout, shipping / tax facts | `references/12-woo-shop-grid-cart-checkout.md` | `bricks:bricks-woocommerce` |
| Popup layout keys, small patterns (ACF repeater loop, sticky bar, stars, icons, placeholders) | `references/13-popup-layout-and-small-patterns.md` | `bricks:bricks-popups` |
| Local Docker lab: HTTPS, mail, PHP errors, CLI render check, `/tmp` trap, backups | `references/14-local-docker-lab.md` | `wp-local-dev` |
| Bricks Ultimate add-on | separate skill `bricks-ultimate` | – |

## Symptom → file

| Symptom | File |
|---|---|
| Element silently disappears after a non-admin / AI save | 06 (`<` / `>` in conditions), 10 |
| Element hidden, no warning, condition looks fine | 06 (unknown condition key = hidden) |
| Tag prints literally as `{…}` | 02 (`:raw`, unknown tag) |
| Template / component shows empty or wrong post data | 02 (context table), 01 |
| Draft posts visible to visitors in a loop | 02 (ACF relationship loop) |
| Filters do nothing, no error | 03 (tables created only on `admin_init`) |
| URL filter parameter ignored | 03 (draft page, comma form) |
| Filter counts wrong / options disabled | 03 |
| CSS rule for `:focus-visible` etc. vanished | 04 (pseudo-class removed from site list) |
| Override of a global class is "too weak" | 04 (selector qualified by element type) |
| Free-shipping bar / full-cart branch missing in Cart v2 | 05 + 06 |
| `is_cart()` true on a normal page | 02 (free-shipping tags) |
| Custom element JS does not run on the frontend | 08 (`$scripts` is builder-only) |
| Whole page fatals after adding a custom tag provider | 08 (hyphen in provider key) |
| `update_post_meta` / WP-CLI write to Bricks content does nothing | 08 (builder capability filter) |
| Pagination empty for a custom query type | 08 |
| `wp_mail` from a custom form action fails | 07, 08 |
| Hundreds of extra queries on every page | 09 |
| Validation errors one by one, token spent, preview shows nothing | 11 |
| Shop-grid preview shows "Hello world"; cart page heavy; free shipping on mixed carts | 12 |
| Checkbox filters empty after a reindex | 03 (full rebuild is queued) |
| Theme style container width hits nested containers; breakpoints refused | 04 |
| HTTPS warning in wp-admin on an HTTPS site; WP core mails silently fail locally | 10, 14 |

## Ground rules (measured)
- Element ids are exactly 6 characters. Give your own (`ab12cd`) when one call must reference another element.
- Never write `<` / `>` comparisons as a non-admin saver; use `==`, `!=`, `empty`, `empty_not`.
- Prefer one targeted settings update over re-sending a whole element tree (40-50x less data, no overwrite).
- After any extension code is installed, render every page it touches: Bricks swallows filter errors and the page is
  silently empty or cut off.
