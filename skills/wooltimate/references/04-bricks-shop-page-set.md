# Shop page set on Bricks in one round (recipe)

**When:** the person asks for several shop pages at once (about, contact, sale, last pieces, brands, FAQ, shipping &
payment, returns, legal pages, footer) on a Bricks site with WooCommerce. Measured: about 40 tool calls for 11 pages,
1 menu and 1 footer. The single-section fast path and the general rules are in the plugin guides – read
`page-building` and `bricks#build` first; this file is the order for a **whole set** and the traps met on the way.

## Order
1. **Survey once:** `design-profile` (summary), then `bricks/get-design-context {"responseFormat": "summary"}` for the
   tokens (`--primary`, `--space-*`, `--radius-*`, `--shadow-*`, `--text-*`) and the theme style. Use only these in the
   CSS you send – no raw hex / px.
2. **Plan one shared BEM set for all pages** with a short prefix (e.g. `shp-`): page hero, section, section head, card
   grid, info card, CTA band, listing layout, legal text. Check names and tokens in one read:
   `wooltimate/bricks-resolve {"html", "css"}`.
3. **Static frame per page:** `bricks/create-post` (draft) → `bricks/commit-html-css-page-import` with
   `custom_css_policy: "forbid"`. The **first** import creates the classes; later imports bind them by name. If Bricks
   warns about `rem`, apply the returned reference with `acknowledgeWarnings: true` (nothing is written before that).
4. **Dynamic parts with `bricks/add-element` and your own 6-character ids** (so filters / pagination can point at them in
   the same call): term loop for categories / brands; product loop with `onSale: true`, a `tax_query`, or
   `orderby: "meta_value_num"` + `meta_key: "total_sales"` (best sellers); the card is an existing component as the
   loop's child `{"cid": "<component id>"}`. Avoid `orderby: "rand"` (the write notes warn; it defeats caching).
5. **Filters** on the loop id (file `05-bricks-product-filter-panel.md`).
6. **Template clash check** before you call a page done: which templates draw on it (`theme-layout-sources {"id"}`) –
   a content template and hooked section templates (breadcrumbs after the header) can add a second h1 (file
   `06-bricks-one-h1.md`).
7. **Menu:** `menu-item-add` (kind content). Then check that the header really uses that menu – a header built from
   loose `text-link` elements ignores it (tell the person).
8. **Footer:** `bricks/create-template {"type": "footer"}` with `templateConditions: [{"main": "any"}]`, content by
   import with `documentPurpose: "template-content"`. Created as a draft; publishing replaces the live footer site-wide
   – say so and publish only on the person's word.
9. **Verify each page:** `preview-render` (draft) and, once published, the real HTML: status 200, exactly one `<h1>`,
   the footer present, the element count you expect.

## Import traps (measured)
- Read the import answer's `warnings[]`: every CSS declaration that did not become a Bricks setting is listed
  (`kept_as: custom_css` / `dropped`, `suggested_key`). `background:` shorthand with an image or gradient and a one-sided
  `border` stay custom CSS (plain `background-color:` converts); on 2.5 `box-shadow` is native, on 2.4.6 it is not.
  Set the rest on the class (`wooltimate/bricks-class-update`) or use a utility class.
- After a commit `source_ids` maps the HTML `id`s to the saved element ids – use them in the next writes.
- A later import whose CSS **redefines** a class that already exists is refused
  (`bricks_conflict_duplicate_global_class_name`). Leave that class's rules out of the CSS – the name in the HTML binds
  it – and change the class itself if its style must change.
- A palette colour whose value is `var(--x)` may be reported `undefined` by the resolver although the front end prints
  `--x`; check the page HTML before you "fix" it.

## What a shop page set usually holds (background, 2026 practice)
| Page | Must have |
|---|---|
| Contact | form (privacy link, spam protection), phone, e-mail, map, opening hours, company data, reply time |
| Sale | live offers with end dates, filterable list; a struck-through "old" price must be a real earlier price |
| Last pieces / discontinued | the marked products (file `07-product-recipes.md`), "last N in stock", no back-order promise |
| Shipping & payment, returns | methods, costs, times, pickup points; the withdrawal process step by step |
| Brands | A–Z list with logos, each brand linking to a filtered list |
| FAQ, 404 | grouped short answers; 404 with search, top categories, a real 404 status |
| Legal pages | terms, privacy, imprint / company data, cookie notice, accessibility statement – which are required depends on the country: let the person confirm the list and the texts |

Home page order that tests well: utility / trust bar → header with a visible search → one hero offer (its image is the
LCP element: not lazy, preloaded) → category tiles → offers → new / popular → brands → buying help → trust block →
newsletter → footer. Product cards: image, name, 2–3 key specs, price (+ sale), rating, stock, add to cart; touch
targets ≥ 44 px.
