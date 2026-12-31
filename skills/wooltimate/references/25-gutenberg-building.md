# Building with Gutenberg: pages, patterns, navigation, ACF and bindings

**When to read:** a page, pattern or menu is built in the block editor, or a block should show ACF / JetEngine data.
Block paths, the write loop and templates: guide `gutenberg`; JetEngine blocks: `references/20`; ACF values and rows:
`references/24`. Measured on Wooltimate AI 1.2.1 – 1.2.17, WordPress 7.2,
WooCommerce 11.4, block theme.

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
- **Starting patterns of a post type** (`blockTypes: ["core/post-content"]` + `postTypes`) open as a chooser only while
  the person's own editor preference `core.enableChoosePatternModal` is on – a fresh account shows them, an existing
  admin may get an empty canvas. Test editor features with the site owner's account, not only a new one. Copies
  registered for this also appear on the Site Editor's Patterns page (register them with `inserter: false`). (WordPress 7.2.)

## Markup that rendered correctly
Table `<!-- wp:table {"hasFixedLayout":true,"className":"is-style-stripes"} -->` with `<figure class="wp-block-table is-style-stripes">`; list
`wp:list` + `wp:list-item`; accordion `wp:details` (`<details class="wp-block-details"><summary>`); a box = `core/group`
(`backgroundColor`, `style.border.radius`, `layout.type:"constrained"`) with `core/buttons`. Third-party block names:
`block-types {"search":"fluent"}` (the `dynamic` flag shows server-rendered blocks).

## Block markup written by hand: shapes that validate (WordPress 7.2, WooCommerce 11.4)
A block whose saved shape differs from what the editor expects opens as "invalid" or loses a setting without an error.
Check every hand-written block with `block-validate` (or by opening it in the editor) before saving.
- **Alignment of heading, paragraph, post title:** `"style":{"typography":{"textAlign":"center"}}` with the class
  `has-text-align-center`. The old `textAlign` / `align` attribute is the deprecated shape (the editor rewrites it on
  the next save; a validator may call it "not an attribute").
- **Product Collection skeleton:** `queryId` unique on the page; category `query.taxQuery.product_cat:[<id>]`; hand-picked
  ids in `query.woocommerceHandPickedProducts` as **strings**; `collection`
  `woocommerce/product-collection/product-catalog` or `…/hand-picked`; `displayLayout {type:"flex", columns, shrinkColumns}`;
  inside `woocommerce/product-template` → `product-image`, `core/post-title` (with
  `__woocommerceNamespace: "woocommerce/product-collection/product-title"`), `product-price`, `product-button`. Leave an
  empty object attribute out (`"taxQuery":{}` comes back as `[]`). The old `handpicked-products`, `product-category`,
  `product-on-sale` … blocks are deprecated (`inserter: false`): build new lists with Product Collection.
- **Cover:** saved order `<span …__background>` → `<img …__image-background>` → `__inner-container`; `dimRatio: 50`
  gives only `has-background-dim`; a palette overlay is `overlayColor` (class `has-<slug>-background-color`). A
  `size-full` class on its image makes the block invalid. A sized image in other blocks needs
  `style="width:Npx;height:auto"`. Featured Product holds inner blocks (`productId`, `mediaId` + `mediaSrc`, `dimRatio`,
  `minHeight`).
- **A template part copied out of a registered pattern carries `"theme":"<active theme folder>"`** – remove the attribute
  before you save it into stored content, or the part stays tied to that theme's copy.
- **Product blocks inside `wp:pattern` lose the product:** in the single-product template or a Product Template, a
  `<!-- wp:pattern {"slug":…} /-->` renders its blocks without `postId` / `postType` – price and button stay empty or show
  another product. Put the product blocks directly into the template / part. A template that pulls a file pattern this
  way also shows that region locked in the editor.
- **Colour on WooCommerce blocks:** use the `textColor` attribute; a `style.color.text` preset reference
  (`var:preset|color|x`) is written literally into the inline style of e.g. `woocommerce/breadcrumbs` and has no effect.
- **Review pagination labels assume oldest-first.** With newest-first reviews set `label` on
  `product-reviews-pagination-next` ("Older reviews") and `-previous` ("Newer reviews").
- **Per-device hiding (WordPress 7.2):** `"metadata":{"blockVisibility":{"viewport":{"mobile":false}}}` (also `tablet`,
  `desktop`); the breakpoints come from theme.json `settings.viewport` (default 480 / 782 px).
- **Preset slugs with a digit change in CSS:** slug `2xs` becomes `--wp--preset--font-size--2-xs` and `has-2-xs-font-size`.
  Renaming such a preset means replacing the attribute, the class and the variable, in saved template parts too.
- **A width typed into a template** (`"contentSize":"1670px"`) ignores the site's width setting: use
  `var(--wp--style--global--wide-size)`.
- **Icons (WordPress 7.2 `core/icon`):** `lock` / `unlock` are not public icons and render empty on the front end – pick
  from the public set and look at the page.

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
- **A Styles → Blocks → <block> → Elements setting (Heading, Link, Button) "does nothing".** WordPress prints it as
  `:root :where(.wp-block-x h3)` – weight (0,1,0). A theme rule with two classes (`.filters .title {font-size}`) beats it
  without `!important` and without any notice. Measure: change the value in the editor without saving
  (`wp.data.dispatch('core').editEntityRecord('root','globalStyles',<id>,{styles})`) and read `getComputedStyle` on
  **every** affected element – one element is not enough, a one-class rule elsewhere may let it through. Fix: put the
  look into `theme.json` `styles.blocks.<block>.elements.<element>` and keep only spacing in the theme CSS. Also: the
  Heading panel of a block's Elements offers colour only; a size there comes from `theme.json` and cannot be set in the
  panel – try a setting in the screen, not only in the data. (WordPress 7.2.)
- **WooCommerce's Product Template is fluid already.** With "responsive" on it gets `wc-block-product-template__responsive
  columns-N`: for N = 2 `repeat(auto-fill, minmax(max(150px, calc(50% - .625em)), 1fr))` (3: `33.33%`, 4: `25%` …), 1.25em gap. A theme column rule
  (media queries on the window) hides it – look before writing one. A larger `gap` than 1.25em fits one column fewer;
  then write the formula yourself, e.g. `repeat(auto-fill, minmax(max(min(MIN, (100% - gap) / 2), (100% - gap * (N - 1)) / N), 1fr))`
  (at most N, at least 2 columns). The carousel layout sizes its cards with a container query: if the theme makes the
  list `display: grid`, the cards grow to ~400 px – give it `display: flex` back. Measure columns and card width at
  10 – 15 window widths, both sides of each breakpoint. (WooCommerce 11.4.)
- **`blockGap` in two directions:** write `{"top":"0","left":"var:preset|spacing|40"}`. A string such as
  `"0 var(--wp--preset--spacing--40)"` is dropped without an error: WordPress keeps a gap string only if it is a single
  `var(--…)` or contains no `(` (`wp_sanitize_block_gap_value()`, WordPress 7.2).

## WooCommerce blocks in templates
Measured on WooCommerce 11.4 with a block theme.
- **Several Mini-Cart blocks on one page share one product-count colour:** the value is one common state and the last
  block's value wins; a block without its own colour after a coloured one leaves the bubble in the text colour (white
  on a dark header). Give every Mini-Cart the same colour, or none.
- **A Product Collection moved into its own template part** shows WooCommerce's 30 px bottom margin that the template
  used to absorb: set `margin-bottom: 0` on it. Move the whole list (with its filters) into the part, not only its inner
  blocks – opened alone, inner blocks have no list context.
- **`woocommerce/all-products` cannot be switched off.** Its editor script also registers the product image, price,
  button, SKU, rating … blocks; with it unregistered (Block Manager or `unregister_block_type()`) templates open with
  `core/missing` blocks. Measure: switch every unused block off at once, open every template, count `core/missing`.
  Keep it registered and hidden from the inserter instead.
- **Cart, Checkout and My Account blocks live in the page content**, not in the template: the `page-cart` /
  `page-checkout` template is only the frame. To change them, edit the page (`content-get` on the page set in
  WooCommerce → Settings → Advanced), not the template or the pattern it was inserted from. The block cart has no
  shipping calculator (only a note); the checkout's address line 2 / company / phone visibility is a store option
  (`woocommerce_checkout_*_field`), not the block attribute (that is read once, when the option is empty).
- **A posts page set without a static front page does nothing:** `page_for_posts` works only with
  `show_on_front = page` (+ `page_on_front`). With `show_on_front = posts` WordPress ignores it.

## Not possible / not measured
Publishing a Gutenberg page or a pattern with an agent connection (needs an admin connection or a person); batching a whole
page into one write call; Gutenberg SEO fields.
