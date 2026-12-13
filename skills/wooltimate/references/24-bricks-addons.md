# Bricks add-ons: ACF options pages, BricksExtras, Bricks Ultimate add-ons, Core Framework, WP Grid Builder, Advanced Themer

**When to read:** a Bricks site uses one of these and the task builds with it or reads its data. Guides `bricks`, `acf`,
`bricks-ultimate`, `core-framework` come first; skill `bricks-field-notes` has general Bricks traps. Measured on
Wooltimate AI 1.2.1 with Bricks 2.5; the "As of 1.2.2" lines name what changed since.

## Bricks writes: prerequisites (check before the first write)
- Bricks -> Settings -> AI / MCP: the abilities switch on and the MCP setting not off – otherwise the catalogue has no
  `bricks/*` writer. Bricks -> Settings -> Post types must list the target type (page, your CPTs). As of 1.2.2
  `wooltimate-context` says both in one line ("Bricks: its own AI / MCP tools (bricks/*) are on|off; it edits these post
  types: …"), and a refusal carries Bricks' own reason and `vendor_code` (`bricks_not_enabled_on_post_type`: tick the type
  in Bricks, it is not a missing right). An agent without publish rights: `status:"draft"`.
- `bricks/create-global-class {"name":"card","settings":{"_padding":{…},"_border":{…},"_background":{"color":{"hex":"#fafafa"}}}}`
  -> class id; apply with `bricks/update-element {"postId":34,"elementId":"abc123","settings":{"_cssGlobalClasses":["<id>"],"_padding":"","_border":""}}`
  (`""` clears the element's own value). `bricks-class-find {"name":""}` errors – give a prefix.
- `bricks/set-global-variables` needs `variables`, `expectedVariableOwnership` and `expectedCategoryOwnership`: read
  `bricks/list-global-variables` and pass its `variableOwnership` / `categoryOwnership` unchanged in the same call (each
  write answers the new ones). As of 1.2.2 a call missing them names every missing field at once (`missing`) with this
  source; with them a variable is created (measured, undoable). Give the variable a `category` id when categories exist.

## ACF options page + Bricks
1. As of 1.2.2 no wp-admin visit is needed first: before it the menu slug is checked against the active plugins', the
   theme's, the post types' and taxonomies' names, and the answer says so (choose a slug of your own, e.g. `ceg-adatok`).
2. `wooltimate-destroy` `acf-options-page-update {"menu_slug":"partners","page_title":"Partners","menu_icon":"dashicons-groups"}` ->
   confirm. As of 1.2.2 the default capability on the AI connection is `edit_theme_options` (administrators and this
   connection – no author or editor), so the same connection fills it; `edit_posts` opens it to every writer. A capability
   is widened later only to one your role has, and a page you cannot open only while no field group shows on it
   (`acf_capability_widens`); undoable.
3. `wooltimate-destroy` `acf-group-update` with `"location":[[{"param":"options_page","operator":"==","value":"partners"}]]`,
   fields with your own keys; a select's `choices` is `[{"value":"gold","label":"Gold"}]` (the ACF native object form is
   refused: `acf_field_invalid`); a repeater has `sub_fields`.
4. Values: `acf-value-update {"object":"<post id>","values":{"field_x":"…"}}` (field **keys** only), rows
   `acf-rows-add {"object":…,"field":"partner_list","rows":[{"values":{"name":"…"}}]}`, read `acf-rows-get`.
5. Bricks tags: `bricks-dynamic-tag-find {"query":"partner"}` -> `{acf_partner_intro}`, `{acf_partner_list_name}`; loop:
   `{"name":"block","settings":{"hasLoop":true,"query":{"objectType":"acf_partner_list"}}}`.
**Trap:** Bricks reads options-page fields only from the standard `option` storage (`get_field( …, "option" )`). As of
1.2.2 a new page stores there by default (`object` `"options"` for the value tools); a page with its own `post_id` is not
shown by Bricks or theme tags (its answer says so), and "options" is taken only while no code-registered page uses it. A select sub-field prints its value (`gold`), not its label.
An unknown `{acf_…}` tag prints literally – look it up first.

## BricksExtras 1.7
Every element is off on a fresh install; each is a separate setting (`bricksextras_<feature>` = `1`). As of 1.2.2:
`wooltimate-write` `described-value-set {"plugin":"bricksextras","field":"bricksextras_countdown","value":true}` (undoable;
switching one off asks the person's yes – it vanishes from every page; the Shortcode Wrapper is not switched on here);
Bricks lists the element from the next request. A request for a switched-off element names its switch. The
element name is the class name without hyphens: `xcountdown`, `xreadmoreless`, `xproaccordion`, `xdynamictable`,
`xtableofcontents`, `xsocialshare` … A request for an element that is off fails like an unknown element.
Countdown sequence: `bricks-element-schema-find {"element":"xcountdown","query":"date"}` -> add
`{"name":"xcountdown","settings":{"mode":"fixed","date":"{je_event_ev_date}"}}` with `bricks/add-element` (the answer's
`wooltimate_notes` warns that `fields` / `fieldsFixed` are empty and would show nothing) -> read
`bricks/get-element-schema {"elementName":"xcountdown","controlKeys":["fields","fieldsFixed"]}` -> `bricks/update-element`
with both lists: `[{"format":"%D days","type":"days","value":3},{"format":"%H hours","type":"hours"},…]` (`fields` =
non-fixed mode, `fieldsFixed` = fixed; fill both). Tokens `%D %H %M %S`. Check the time zone on the page (not measured).

## Bricks Ultimate 2.5 and its add-ons
- `bu-settings-get` (state, 8 module switches, element lists) and `bu-settings-set {"modules":{"product_el":true}}`
  (undoable; `enable_elements` / `disable_elements`, `enable_woo_elements`); `bu-element-keys` lists query keys (some names
  are spelled oddly by the plugin: `buQueryTpes`, `wooQueryTpes`). Without BU: `wooltimate_bu_unavailable`. Without a
  licence, wishlist / compare fail silently (400).
- Add-ons (Frequently Bought Together, Product Addons, Buy X Get Y) keep their data in `_bu_*` meta. As of 1.2.2
  `meta-get` shows them (`profile_keys` lists each with an example) and `meta-update` writes them while the add-on is
  active: `_bu_fbt_mode`, `_bu_fbt_layout`, `_bu_fbt_items` (`[{"product_id":31,"discount_type":"percentage","discount_value":"10"}]`),
  `_bu_pa_product_addons_enabled`, `_bu_pa_product_addons_groups`, `_bu_bxgy_rule` (on a `bu_bxgy_rule` post). Discounts
  move money: confirmation on every level. Undoable. FBT shows on a Bricks theme only through a BU element / Woo template (not confirmed).

## Core Framework 2.1
`design-profile` shows `classes: 0` until the person chooses a preset and syncs in Core Framework's own screen (as of
1.2.2 its `framework.usage` then says not to use framework class names); the
plugin's REST routes need a browser nonce (as of 1.2.2 checked), so `rest-write` cannot drive them. Until then build with your own global class
(above). Do not edit CF's classes (it regenerates them).

## WP Grid Builder 2.3 (+ Bricks add-on)
`wpgb-inventory` (read) lists grids, cards, facets, the index (`total`, rows per facet) and where they are used. Creating a
facet or grid through `rest-write` is not measured (as of 1.2.2: the `wpgb/v2/item` route takes `object` – e.g.
`facets` –, `data` and `id`; the lab's `type` / `name` were wrong names). As of 1.2.2 `bricks/add-element`
takes `wpgb-facet` with `{"id":"<facet id>","grid":"<grid id or the loop element id>"}` (and `style`, `element_id`) and
`wpgb-grid` with `id` – their controls exist only inside the builder, Wooltimate AI supplies them for its own call.
`index.total: 0` = nothing indexed yet: WP Grid Builder indexes in the background through a request the site sends to itself
(loopback) or WP-Cron; as of 1.2.2 `index.queued` counts the waiting jobs and the hint names the condition – where loopback
is blocked (local Docker, password-protected staging) the person runs the index in WP Grid Builder -> Facets. It filters Bricks `post` loops; a JetEngine
loop is not measured.

## Advanced Themer
Extends the builder interface; no front-end data and no tool needed. Its settings appear only after a first save. Not
measured further.
