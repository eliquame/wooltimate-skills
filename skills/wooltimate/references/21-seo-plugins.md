# SEO plugins: Yoast, Rank Math, SEOPress and the `seo-*` tools

**When to read:** the site has an SEO plugin and the task sets titles, descriptions, robots or social fields, or a
`seo-*` call answers an error. SEOPress and Rank Math basics and the silent-failure check are in
`references/15-vendor-plugins.md` and guide `seo` – this file adds the measured call sequences per plugin.
Measured on Wooltimate AI 1.2.1 (Yoast: from 1.2.2); one SEO plugin active at a time (two collide: double titles and
canonicals). Every `seo-*` answer names the plugin it wrote (`plugin`); `warnings` in it is about the site – tell the
person once (two SEO plugins active; Rank Math's output off, see the trap below).

## Which plugin do the tools write?
| Active plugin | `seo-get` / `seo-update` / `seo-meta-bulk` / `seo-robots-bulk` | `woo-product-create {seo_title, seo_description}` |
|---|---|---|
| SEOPress (+ PRO) | yes | yes |
| Rank Math | yes (needs the registration step below) | yes |
| Yoast SEO (also Premium, Local, WooCommerce) | posts, pages, products, categories / tags: yes (from 1.2.2) | yes |
| two of them, none picked | off – `wooltimate-context` says why | `seo_plugin_missing` |
| none | no | no |

## Yoast (from Wooltimate AI 1.2.2)
Same calls as Rank Math; `plugin:"yoast"`. Writes the `_yoast_wpseo_*` keys of the item; the page `<head>` shows them at
once and Yoast refreshes its own index of the item by itself (also after an undo). Differences:
- no `max_*` fields (`seo_field_unsupported`); **one** focus keyphrase (`focus_keyword` without commas, else
  `seo_invalid_value`);
- `noindex:false` on a content type Yoast keeps out of search engines forces "index" on that item (`notes` say so);
- categories / tags: written into the term's own entry of Yoast's term setting (title, description, canonical,
  noindex, social / X fields, focus keyphrase; no nofollow / adv robots); the undo puts back only that entry;
- canonical / robots from a person's connection below editor: `seo_role_blocked` (Yoast's "advanced settings for
  authors" switch); the agent connection is not limited by it.
Verify on the page: `<title>`, `description`, `robots`, `canonical`, `og:*`, `yoast-schema-graph` JSON-LD.

## Rank Math (measured on 1.0.x)
| # | Gate | Tool | Input |
|---|---|---|---|
| 1 | read | `seo-get` | `{"type":"post","id":28}` – `type` is **required**; answer: `plugin:"rank-math"`, `fields`, `writable` |
| 2 | write | `seo-update` | `{"type":"post","id":28,"title":"…","description":"…","social_title":"…"}` |
| 3 | write | `seo-update` | `{"type":"post","id":31,"noindex":true}` – robots fields are **flat**, not `robots:{…}` (`invalid_input`) |
| 4 | write | `seo-robots-bulk` | `{"ids":[28,29,30],"nofollow":false}` – max 50; `type` defaults to `post`; one call is about 5x faster than single updates |
| 5 | write | `seo-meta-bulk` | `{"items":[{"id":28,"title":"…","description":"…"},{"id":29,"description":"…"}]}` – max 50; `dry_run` first (before → after, length notes per item); one change, one undo |

Writable fields (all plugins): `title, description, canonical, noindex, nofollow, noimageindex, nosnippet, noarchive,
max_snippet, max_video_preview, max_image_preview, social_title, social_description, social_image` (media id)`,
twitter_title, twitter_description, twitter_image, focus_keyword` – `seo-get` → `writable` lists the ones of this plugin
and object (SEOPress: no `noarchive` / `max_*`; Yoast: no `max_*`; terms: no nofollow / adv robots). Many titles / descriptions:
`seo-meta-bulk` (one call instead of one `seo-update` per item: measured 11.7 s → 2.4 s for 5 items).

**Trap – `seo-update` is `ok`, `seo-get` returns the values, the page `<head>` shows nothing from Rank Math:** Rank Math
prints nothing until its registration is connected or skipped (no connected account, not skipped, no skip constant).
From 1.2.2 the `seo-*` answers and `wooltimate-context` carry this as a warning line. Not fixable by tools: tell the person to open Rank Math's start page in wp-admin and connect or
skip the registration (a setup-wizard step is not needed), then re-check the `<head>`: exactly one `<title>`, one
`description`, one `og:title`, `robots` as written. Sitemap: `/sitemap_index.xml`.

## SEOPress (measured on 10.x)
Same calls as Rank Math (`seo-get`, `seo-update`, `seo-meta-bulk`, `seo-robots-bulk`); the output is right on the first try (no
registration step). Sitemap: `/sitemaps.xml`. A PRO licence slows each WordPress start a little (about 1.5 s on a small
test site); the tools themselves stay fast. Its own `seopress/get-*-settings` abilities exist (admin-only readers).

**Two company blocks:** `knowledge_graph` (free) and `local_business` (PRO) are stored apart; changing one leaves the other.
Read both with `diag-plugin-settings {"plugin": "seopress", "section": "…"}`, write both in one
`wooltimate-write {"calls": [...]}` with two `seopress-site-settings` calls and the same `logo_id`. `local_business` also takes
`image_id` (business photo; empty = the knowledge graph logo is printed), `email`, `area_served` and `same_as` (each the whole
list). It is printed only on the home page or the page chosen in SEOPress, only with a street address and the Local Business
module on (`notes` in the answer says so). An older PRO without these fields refuses them: update it first.

## Errors and traps (all three)
| Sign | Cause | Do |
|---|---|---|
| `invalid_input` "type is a required property" | `type` is required on `seo-get` / `seo-update` | send `"type":"post"` (or `term`) |
| `wooltimate_unavailable` on `seo-sitemap-scan` | page-weight measuring is switched off (Diagnostics -> Measurements) | fetch the sitemap yourself, or ask the person to switch it on |
| the tool is called `seo-sitemap-scan` | not `-check` | `did_you_mean` helps |
| `noindex` on every page | "discourage search engines" (`blog_public = 0`) | not the SEO plugin; see `15` |
| a placeholder (`{shop:phone}`) shows raw in the meta description | it is replaced while blocks render (`render_block`, a block binding); the SEO plugin reads the stored `post_content` (`get_post_field`) | replace it on the `the_content` / `post_content` filter in `display` context too, as plain text – or set the description with `seo-update` |

A block binding's `before` / `after` text is invisible in the editor: keep such a prefix as plain text next to the placeholder.
