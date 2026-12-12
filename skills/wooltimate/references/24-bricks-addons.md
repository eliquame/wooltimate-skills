# Bricks add-ons: ACF options pages, BricksExtras, Bricks Ultimate add-ons, Core Framework, WP Grid Builder, Advanced Themer

**When to read:** a Bricks site uses one of these and the task builds with it or reads its data. Guides `bricks`, `acf`,
`bricks-ultimate`, `core-framework` come first; skill `bricks-field-notes` has general Bricks traps. Measured on
Wooltimate AI 1.2.1 with Bricks 2.5.

## Bricks writes: prerequisites (check before the first write)
- Bricks -> Settings -> AI / MCP: the abilities switch on and the MCP setting not off – otherwise the catalogue has no
  `bricks/*` writer. Bricks -> Settings -> Post types must list the target type (page, your CPTs): else every
  `bricks/create-post` answers `wooltimate_vendor_forbidden`. An agent without publish rights: `status:"draft"`.
- `bricks/create-global-class {"name":"card","settings":{"_padding":{…},"_border":{…},"_background":{"color":{"hex":"#fafafa"}}}}`
  -> class id; apply with `bricks/update-element {"postId":34,"elementId":"abc123","settings":{"_cssGlobalClasses":["<id>"],"_padding":"","_border":""}}`
  (`""` clears the element's own value). `bricks-class-find {"name":""}` errors – give a prefix.
- `bricks/set-global-variables` failed twice with `invalid_input` (`expectedVariableOwnership`, then
  `expectedCategoryOwnership`; the values come from `list-global-variables`) – creating a variable was not achieved.

## ACF options page + Bricks
1. A site admin opens wp-admin once (else `acf_menu_slugs_unknown`).
2. `wooltimate-destroy` `acf-options-page-update {"menu_slug":"partners","page_title":"Partners","menu_icon":"dashicons-groups","capability":"edit_posts"}` ->
   confirm. **Give `capability:"edit_posts"` at creation**: the default needs `manage_options` (`acf_options_forbidden`
   even on a full connection) and widening later is refused (`acf_capability_widens`).
3. `wooltimate-destroy` `acf-group-update` with `"location":[[{"param":"options_page","operator":"==","value":"partners"}]]`,
   fields with your own keys; a select's `choices` is `[{"value":"gold","label":"Gold"}]` (the ACF native object form is
   refused: `acf_field_invalid`); a repeater has `sub_fields`.
4. Values: `acf-value-update {"object":"<post id>","values":{"field_x":"…"}}` (field **keys** only), rows
   `acf-rows-add {"object":…,"field":"partner_list","rows":[{"values":{"name":"…"}}]}`, read `acf-rows-get`.
5. Bricks tags: `bricks-dynamic-tag-find {"query":"partner"}` -> `{acf_partner_intro}`, `{acf_partner_list_name}`; loop:
   `{"name":"block","settings":{"hasLoop":true,"query":{"objectType":"acf_partner_list"}}}`.
**Trap:** Bricks reads options-page fields from the standard `option` storage; a value saved under the page's own slug
does not show, and the tool refuses `post_id:"options"` (`acf_storage_not_allowed`). As of 1.2.1 make the values visible in
Bricks by saving them once in the ACF options screen in wp-admin. A select sub-field prints its value (`gold`), not its label.
An unknown `{acf_…}` tag prints literally – look it up first.

## BricksExtras 1.7
Every element is off on a fresh install; each is a separate setting (`bricksextras_<feature>` = `1`). As of 1.2.1 this is
not possible through the tools: tell the person to switch the elements on in BricksExtras' settings (wp-admin). The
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
- Add-ons (Frequently Bought Together, Product Addons, Buy X Get Y) keep their data in `_bu_*` product meta: **hidden
  from `meta-get` and refused by `meta-update`** – As of 1.2.1 the AI can neither read nor set them; the owner configures
  them on the product screen. FBT shows on a Bricks theme only through a BU element / Woo template (not confirmed).

## Core Framework 2.1
`design-profile` shows `classes: 0` until the person chooses a preset and syncs in Core Framework's own screen; the
plugin's REST routes declare no arguments, so `rest-write` cannot drive them. Until then build with your own global class
(above). Do not edit CF's classes (it regenerates them).

## WP Grid Builder 2.3 (+ Bricks add-on)
`wpgb-inventory` (read) lists grids, cards, facets, the index (`total`, rows per facet) and where they are used. Creating a
facet or grid is not possible through the tools (`wpgb/v2` routes declare no arguments), and `bricks/add-element` with
`wpgb-facet` fails (`bricks_invalid_elements` "Expected a registered setting"): its controls exist only inside the
builder. Tell the person to add facets / grids in the Bricks builder. `index.total: 0` = nothing indexed yet (re-index in the
plugin; on a site with working background requests the queue runs by itself). It filters Bricks `post` loops; a JetEngine
loop is not measured.

## Advanced Themer
Extends the builder interface; no front-end data and no tool needed. Its settings appear only after a first save. Not
measured further.
