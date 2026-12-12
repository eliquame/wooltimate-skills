# SEO plugins: Yoast, Rank Math, SEOPress and the `seo-*` tools

**When to read:** the site has an SEO plugin and the task sets titles, descriptions, robots or social fields, or a
`seo-*` call answers an error. SEOPress and Rank Math basics and the silent-failure check are in
`references/15-vendor-plugins.md` and guide `seo` – this file adds the measured call sequences and the Yoast answer.
Measured on Wooltimate AI 1.2.1; one SEO plugin active at a time (two collide: double titles and canonicals).

## Which plugin do the tools write?
| Active plugin | `seo-get` / `seo-update` / `seo-robots-bulk` | `woo-product-create {seo_title, seo_description}` |
|---|---|---|
| SEOPress (+ PRO) | yes | yes |
| Rank Math | yes (needs the registration step below) | yes |
| Yoast SEO (also Premium, Local, WooCommerce) | **no** – `unknown_tool` | `seo_plugin_missing` – leave the fields out |
| none | no | no |

## Yoast: what to do
As of 1.2.1 the AI cannot write Yoast titles, descriptions or robots through any tool: `seo-*` are unavailable,
`meta-update` on `_yoast_wpseo_*` is refused (`wooltimate_key_denied`), `meta-get` shows them hidden, the bridged
`yoast-seo/*` abilities cover only site-wide settings and the agent role is refused (`wooltimate_vendor_forbidden`).
**Say so at the start and tell the person:** "Yoast is active, so I cannot set SEO titles for you; I can prepare the texts
(title <= 60 characters, description <= 155) and you paste them into each page's Yoast box (or Yoast's bulk editor)."
Do not try other routes. Verification still works: fetch the page and read `<title>`, `description`, `robots`, `canonical`,
`og:*` and the `yoast-schema-graph` JSON-LD. Not measured: how Yoast behaves on a production-type site after a direct
meta write (it renders from its own index there).

## Rank Math (measured on 1.0.x)
| # | Gate | Tool | Input |
|---|---|---|---|
| 1 | read | `seo-get` | `{"type":"post","id":28}` – `type` is **required**; answer: `plugin:"rank-math"`, `fields`, `writable` |
| 2 | write | `seo-update` | `{"type":"post","id":28,"title":"…","description":"…","social_title":"…"}` |
| 3 | write | `seo-update` | `{"type":"post","id":31,"noindex":true}` – robots fields are **flat**, not `robots:{…}` (`invalid_input`) |
| 4 | write | `seo-robots-bulk` | `{"ids":[28,29,30],"nofollow":false}` – max 50; `type` defaults to `post`; one call is about 5x faster than single updates |

Writable fields (all plugins): `title, description, canonical, noindex, nofollow, noimageindex, nosnippet, noarchive,
max_snippet, max_video_preview, max_image_preview, social_title, social_description, social_image` (media id)`,
twitter_title, twitter_description, twitter_image, focus_keyword`. A bulk title / description writer does not exist.

**Trap – `seo-update` is `ok`, `seo-get` returns the values, the page `<head>` shows nothing from Rank Math:** Rank Math
prints nothing until its registration is connected or skipped (no connected account, not skipped, no skip constant).
Not a Wooltimate problem and not fixable by tools: tell the person to open Rank Math's start page in wp-admin and connect or
skip the registration (a setup-wizard step is not needed), then re-check the `<head>`: exactly one `<title>`, one
`description`, one `og:title`, `robots` as written. Sitemap: `/sitemap_index.xml`.

## SEOPress (measured on 10.x)
Same calls as Rank Math (`seo-get`, `seo-update`, `seo-robots-bulk`); the output is right on the first try (no
registration step). Sitemap: `/sitemaps.xml`. A PRO licence slows each WordPress start a little (about 1.5 s on a small
test site); the tools themselves stay fast. Its own `seopress/get-*-settings` abilities exist (admin-only readers).

## Errors and traps (all three)
| Sign | Cause | Do |
|---|---|---|
| `invalid_input` "type is a required property" | `type` is required on `seo-get` / `seo-update` | send `"type":"post"` (or `term`) |
| `wooltimate_unavailable` on `seo-sitemap-scan` | page-weight measuring is switched off (Diagnostics -> Measurements) | fetch the sitemap yourself, or ask the person to switch it on |
| the tool is called `seo-sitemap-scan` | not `-check` | `did_you_mean` helps |
| `noindex` on every page | "discourage search engines" (`blog_public = 0`) | not the SEO plugin; see `15` |
