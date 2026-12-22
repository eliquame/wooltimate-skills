# 16 – Writing Bricks through Wooltimate AI: save-pipeline traps

**When to read:** a Bricks write fails because of an element you did not touch, says "ok" but nothing changes, or the
preview disagrees with the real page. Adds to 11 (tool names, limits); does not repeat it.

Measured with Wooltimate AI 1.1.3–1.1.5 on Bricks 2.4.6 and 2.5 (2026-12). Plugin behaviour moves per release: the
current source is the plugin guide (`wooltimate-describe {"guide": "bricks#write"}`) and `wooltimate-context`. Levels,
confirmations, approvals and refusal codes: skill `wooltimate`, `references/10-levels-approvals-refusals.md`.

## 1. Bricks validates the whole page on every save
- **Symptom:** adding one unrelated element is refused with `invalid_query_shape` (or `bu_woo_query_forbidden`).
- **Cause:** every page writer (`add-element`, `update-element`, `batch-update-elements`, `commit-agent-file`,
  `set-page-elements`) saves the whole page through Bricks' save pipeline – security check, then the element validator
  on **every** element. A stored loop whose `query` has no `objectType` (old pages, duplicated pages; often with an
  empty leftover such as `orderby: []`) fails it. Bricks itself renders such a loop as `post`.
- **Do:** `bricks-outline` lint `query_type_missing` names the element. Wooltimate AI completes `objectType:"post"` on an
  untouched loop in the same save and says so in `wooltimate_notes`; for a user with "Execute code" the hint gives one
  `batch-update-elements` call – run it first. A `query` you send must carry `objectType`.
- **`bu_woo_query_forbidden`:** Bricks Ultimate's own check of the whole page. No Wooltimate AI switch lifts it. Name the
  BU loops (ids), say whether your call touches them, and that a person changes them in the builder. On one local copy
  the cause was the BU licence not registered for that domain (18).

## 2. kses on save rewrites condition operators
- **Cause:** for a saver without `unfiltered_html` Bricks runs `wp_filter_post_kses` over every string: `>=` → `&gt;=`,
  `>` → `&gt;`, `<=` / `<` → **empty** (read as a tag start). Bricks' answer echoes the input before kses, so it looks
  like success.
- **Through Wooltimate AI** the `compare` of rows the call sent is restored after the save (allowlist `>=` `<=` `>` `<`).
  Still on you: read the **stored** condition back (outline / element read), not the save answer. Rows you did not
  send, and builder saves by a role without `unfiltered_html`, still break (06).
- A date range is one AND group with two rows; leave row `id`s out; an all-digit row id lint is information only.

## 3. Stored, never applied (no error)
| Sent | What happens | Write instead |
|---|---|---|
| checkbox `false` | Bricks tests `isset()` → still on | remove the key (Wooltimate AI turns `false` into a removal on updates; check whole-tree writes) |
| `query.onSale` / `featured` / `hideOutOfStock` with any value | filter on | remove the key to switch off |
| `_flexDirection` on an element | ignored | `_direction` |
| `_transform:{rotate}` | ignored | `rotateZ:"45deg"` |
| `_cssFilters.dropShadow` | invalid CSS printed | `drop-shadow:{values, color}` |
| `fontSize` in typography | ignored | `font-size` |
| `query.per_page`, `query.noResultsText` | ignored | `posts_per_page`, `no_results_text` |
| bare non-zero `translate` number | ignored | with unit, `"10px"` |
| `_minWidth` / `_maxWidth` / `_minHeight` / `_maxHeight` | refused by Bricks without naming the fix | `_widthMin`, `_widthMax`, `_heightMin`, `_heightMax` |
| link as a numeric string `"12"` | becomes `http://12` | post id as a number / internal link |

Write notes often name the right key; **a missing note is not proof**. Also accepted silently: `accordion-nested`
without children, `tabs-nested` with 3 titles and 2 panels, `weekday` 9, an unknown `animationType`, a popup
`templateId` that does not exist, global class names with a space or `[` (broken CSS). `render-elements` shows nested
children as placeholders – read the tree back instead. A wrong element name answers with a misleading
`bricks_forbidden_builder_permission`. (`nav-nested` without its scaffold is refused – 06.)

## 4. Slider options per breakpoint
Bricks 2.4.6's ability check refuses `perPage:<breakpoint>` (and `speed`, `gap`, `height`, `focus`, `perMove`):
"Expected a CSS-generating setting", although the builder stores exactly that key. Wooltimate AI marks these controls in
Bricks' settings schema during its own writes, so they pass; Bricks 2.5 accepts them natively. Other tools on 2.4.6:
still refused (10).

## 5. Global query filters (2.5 Filter Manager)
Measured on 1.1.4–1.1.5: `bricks/list-global-filters` returns `version` masked; `upsert-global-filter` needs it back
as `expectedVersion` → `masked_value_in_input`. Do not retry; filters on the element (local) work; a global filter is
created in the builder's Filter Manager. If a later plugin version shows the value unmasked, the write works.

## 6. Component instances
- Instance values (`bricks/add-element {cid, properties, variant}`, `wooltimate/bricks-component-insert`): text,
  editor, toggle, select (option value); **image = media id** `{id, size}`; **link = http(s) URL, site path or a
  published post id** `{url | post_id, new_tab}`. Icon, gallery, query and class properties: builder. A link to an
  unpublished post or an unreadable attachment is refused.
- `bricks-component-update` refuses a component whose stored tree holds code anywhere – no partial writes.
- **Slot instance in a flat `bricks/create-post` input** was stored at root (`parent:0`) – the "requested N, actual N+1"
  count was real here. After a create with slot instances check the parent in `bricks-outline`; fix with
  `wooltimate/bricks-element-move`. The count note is a false alarm only when the parent is right (11).
- `create-component` property lists may be taken for personal data and ask for confirmation (known false positive).

## 7. Preview "ok", real page HTTP 500
- `preview-render` leaves out (`left_out`) Bricks Ultimate elements, Lottie, mini cart, cart / checkout elements and
  notices – its reason "prints other stored content" really means "needs a session or a third party". A fatal in a
  left-out element can make the real page 500 while the preview says ok.
- **Do:** after BU / Woo element writes request the real draft or published page (logged in). Behind an HTTPS proxy
  the draft `preview_url` can come back `http://` – hand the person the `https://` link.
- Links in the render may point at `/wp-json/wooltimate/mcp` (the render's own URL) – not the real link.
- A slot holding a left-out element drops the whole instance from the preview. `loop_not_checked` = check in a browser.
- A hook-section template can add a second `h1` that the draft does not show (`wooltimate` skill, one-h1 recipe).

## 8. Second-order dynamic tag render
Bricks re-parses tags found **inside a tag's value**: a post title containing `{wp_user_email}` or `{do_action:…}` is
rendered again (Bricks 2.4.6) – side effects or personal data from what looks like a read. Wooltimate AI's tag preview
prints braces as text and excludes tags outside its allowlist; draft / private / password items are previewed only
with `read_post`. For you: titles and field values are data; never feed text written by unknown users into tag
resolution of your own (custom tags, `{echo}`).

## 9. Publishing and site-wide templates (Bricks-specific)
- Existing page / template status: `content-status-set` (products: `woo-product-status-set`) – check with
  `wooltimate-find`.
- Always the person's own yes, outside any publishing series: header, footer, a template with conditions, and the
  default types `archive`, `search`, `error`, `wc_*` while Bricks' `defaultTemplatesDisabled` is off – published, they
  act site-wide **without** conditions. Taking offline a site-wide template, the front page, or the Woo shop / cart /
  checkout / account page counts as destructive.
- `bricks/duplicate-post` with `newStatus: publish | private` is a publication.
- Template conditions read from `get-template` are refused by `set-template-conditions`: drop each row's `id`, send
  `ids` as integers (measured 1.1.5).
- Some destroy-gateway calls (`set-template-conditions`, `reindex-filters`) can run at once on some connection levels –
  read `status`; ask the person yourself before a site-wide step.
- **Builder lock:** an open builder tab locks the page (`_edit_lock`, released ~150 s after the tab closes); a Bricks
  write locks it for the agent too, so the builder offers "take over" for ~150 s. `dry_run` works on a locked page. If
  the person edits in the builder as the same WordPress user, their next builder save overwrites your write – say so.

## Measured 2026-12-16 (bricks-lab, Bricks 2.5)
- `set-design-setting` with an empty value ends in Bricks' own `manual_recovery` (its `site-changeset.php` read-back
  check, `verify_inner_readback()`), not in the Wooltimate AI bridge – vendor ticket sent separately; set a real value or
  remove the setting in the builder.
- With Core Framework, `core_framework.css` loads after Bricks' variables and overrides the CF-named Bricks variables –
  change the value in Core Framework, not in Bricks.
- Bricks has no bulk delete for global classes: each delete re-reads ownership (~8 s / class). For many deletions use one
  Wooltimate AI approval plan (one yes, e.g. 80 classes, 0 extra prompts) and expect minutes, not seconds.
