# Building with Gutenberg: pages, patterns, navigation, ACF and bindings

**When to read:** a page, pattern or menu is built in the block editor, or a block should show ACF / JetEngine data.
Block paths, the write loop and templates: guide `gutenberg`; JetEngine blocks: `references/20`; ACF values and rows:
`references/24`. Measured on Wooltimate AI 1.2.1, WordPress 7.2, block theme.

## A page: draft, content, publish
| # | Gate | Tool | Input |
|---|---|---|---|
| 1 | write | `content-draft-create` | `{"post_type":"page","title":"Shipping","content":"<!-- wp:heading -->…"}` -> id, always a draft (`draft` or `pending`) |
| 2 | write | `block-insert` | `{"id":28,"markup":"<!-- wp:block {\"ref\":32} /-->"}` (no `path` = append) |
| 3 | write | `content-status-set` | `{"id":28,"status":"publish"}` |
- Step 3: an **agent connection is refused** (a Gutenberg page is published by a person); on an admin connection it
  answers `confirmation_required` ("cannot be undone" – it is undoable); repeat with `confirm_token` and an
  `idempotency_key`. Count 5-7 calls per page; reads batch with `wooltimate-read {"calls":[…]}` (up to 10).
- An admin connection starts at `draft` level (`level_draft_public`): raise it to `full` on the Connection screen first.
- A parent / slug problem: a 404 on the menu link comes from the slug – take it from `content-get`.

## Synced pattern and navigation
- `pattern-create {"title":"Question box","markup":"<!-- wp:group … -->","sync_status":"synced"}` -> `wp_block` id; place it with
  `block-insert` `<!-- wp:block {"ref":ID} /-->`. An agent connection is refused (`wooltimate_forbidden`: publish rights).
- `navigation-create {"title":"Main","markup":"<!-- wp:navigation-link {\"label\":\"Shop\",\"url\":\"/shop/\",\"kind\":\"custom\"} /--><!-- wp:navigation-link {\"label\":\"Shipping\",\"type\":\"page\",\"id\":28,\"url\":\"/shipping/\",\"kind\":\"post-type\"} /-->"}`
  – a navigation block without `ref` shows the newest menu at once. The tool does not check `url` against `id`: copy the
  slug from `content-get`.

## Markup that rendered correctly
Table `<!-- wp:table {"hasFixedLayout":true,"className":"is-style-stripes"} -->` with `<figure class="wp-block-table is-style-stripes">`; list
`wp:list` + `wp:list-item`; accordion `wp:details` (`<details class="wp-block-details"><summary>`); a box = `core/group`
(`backgroundColor`, `style.border.radius`, `layout.type:"constrained"`) with `core/buttons`. Third-party block names:
`block-types {"search":"fluent"}` (the `dynamic` flag shows server-rendered blocks).

## ACF in blocks (block bindings)
1. Group on a page: `acf-group-update` (destroy gate, confirm) with `"location":[[{"param":"page","operator":"==","value":"31"}]]`.
2. Read the generated field keys: `acf-value-get {"object":31}`; write `acf-value-update {"object":31,"values":{"field_…":"Anna"}}`
   and repeater rows with `acf-rows-add` (max 20 per call; a repeater inside `values` -> `acf_type_unsupported`).
3. Bind: `<!-- wp:heading {"metadata":{"bindings":{"content":{"source":"acf/field","args":{"key":"leader_name"}}}}} --><h2 class="wp-block-heading">Leader</h2><!-- /wp:heading -->`
   – `args.key` is the field **name**. A repeater cannot be shown with a binding.
**Trap:** a binding stays empty unless the field has "Allow in bindings" on. As of 1.2.1 this is not settable through the
tools: tell the person to tick it on the field group's field in wp-admin, then re-check the front end.

## JetEngine in blocks
See `references/20`: listing item made in JetEngine, grid placed with `jet-engine/listing-grid` (`lisitng_id`), front end
verified by counting `jet-listing-grid__item`.

## Custom CSS on a block theme
For the person's own CSS or a plugin's (measured on WordPress 7.2 block themes); what a block setting does differently
on the page: guide `gutenberg`, chapter `page-differs`.
- `:is()` weighs as much as its strongest member: one strong selector inside lifts all the others, and a later, simpler
  rule no longer wins.
- A child-theme rule with the same weight loses to a parent-theme stylesheet loaded later: double the class
  (`.card.card`) rather than `!important`.
- A setting that must beat the theme's CSS without changing the default look: set a CSS variable on the block only when
  the setting is chosen, and print the rule as `.block.block[style*="--var:"] .part`.
- A block's own stylesheet is printed only on pages that hold that block.

## Not possible / not measured
Publishing a Gutenberg page or a pattern with an agent connection (needs an admin connection or a person); batching a whole
page into one write call; WooCommerce blocks and Gutenberg SEO fields in this round.
