# 09 – Performance (measured)

Measured on Bricks 2.4.6, WooCommerce 11.3.1, WordPress 7.1, PHP 8.3, **no persistent object cache**, logged-out
requests, per-caller query counts (2026-12). Read `bricks:bricks-performance` first.

## Biggest single win
A persistent object cache (Redis / Memcached) removes most of the per-request query overhead below without code:
Bricks caches several lookups with `wp_cache_set(…, DAY_IN_SECONDS)`, which is useless without one.

## Per-request query sinks and tested workarounds
| Source | Measured cost | Workaround (tested) |
|---|---|---|
| Variation swatches setting on (`woocommerceUseVariationSwatches`): an `init:100` admin-column helper reads `bricks_swatch_type` term meta **per global attribute** on every request | +1 query per attribute taxonomy; with 260 attributes ~ +260 queries, 50–100 ms per page | prime once on `init:99`: `update_termmeta_cache( <all attribute ids> )` (one query); or turn swatches off if no product uses them |
| `Database::get_all_templates_by_type()` reads the template type meta per template | +1 query per template (20 templates = 20) on every page | Bricks' own action (since 2.3.6): `add_action( 'bricks/database/get_all_templates_by_type/after_query', fn( $ids ) => $ids && update_meta_cache( 'post', array_map( 'intval', $ids ) ) );` |
| `Setup::get_image_sizes()` on the frontend (product gallery controls) calls `get_option()` for missing `*_size_w/_h/_crop` names | +18 queries, 4–6 ms per request | `wp_prime_option_caches( [ …the missing names… ] )` on `after_setup_theme` 99 **and again on `init` 9999** for the sizes registered later by WooCommerce / the theme (only the new names) – measured: `after_setup_theme` alone 18 → 9, both hooks 18 → 0; missing names go to the notoptions cache |
| SVG element with attachment / dynamic source | 2 queries per SVG (post + attached file meta); 37–43 SVGs = 74–86 queries | prime SVG attachment posts on `template_redirect` (`_prime_post_caches( $ids, false, true )`); fine for a few hundred SVGs |
| Template `WP_Query` (`templates.php`) and internal links (`get_the_permalink` per linked post) | ~11 each | object cache only |
| Query filters (15 filters + 1 loop) | +47 queries, +48 ms per view; AJAX responses 21–24 KB | keep filter count modest |

- Option priming helps only if it runs **before** the first read. Code reading on `init` / render can be fixed from a
  snippet plugin; code reading during `plugins_loaded` needs a mu-plugin.
- Always measure before / after and revert ineffective fixes.

## CSS weight
- `cssLoading: file` (admin setting) + "regenerate CSS files": home HTML −30 KB (−6.5 %), product HTML −36 KB (−9 %),
  +8–10 cacheable requests; no measurable TTFB change. Bricks falls back to inline CSS for missing files.
- External CSS on a clean Woo site: ~358 KB, of which Bricks ~152 KB and Bricks Ultimate ~91 KB (loaded on every page –
  see skill `bricks-ultimate`).
- Advanced Themer printed ~38 KB of inline CSS on a product template using its features (173 B elsewhere);
  `cssLoading: file` does not cover it.
- Palette variables + colour utility classes: ~300 B inline on every page for a 6-colour palette with dark mode.
- Global classes print once per page; per-element styles print per instance (class wins from the second use, see 04).

## Images
- Above-the-fold (hero) image: set `loading:"eager"` on the image element – Bricks then writes a real `src` and
  `fetchpriority="high"` instead of the JS lazy placeholder. Lazy loading a hero image hurts LCP.
- With Bricks lazy loading the `src` is an SVG placeholder and the real URL is in `data-src` / `data-srcset` – check
  those when verifying.

## Bricks Ultimate
~91 KB CSS + inline block on every page, ~10 queries per view, front-end option writes – see skill `bricks-ultimate`.
