# 08 – Extending Bricks in PHP / JS (measured)

Measured on Bricks 2.4.6 with a small mu-plugin lab (custom element, nestable element, 9 custom tags, custom query
type, provider loop, form action, condition group), 49 hooks traced live (2026-12). Read `bricks-development` and the
`bricks:bricks-custom-elements`, `-custom-controls`, `-custom-dynamic-data-providers`, `-hooks-reference` skills first.

## General
- Put extension code in a mu-plugin or child theme (or include file), prefix every name, and **scope global filters**
  (`bricks/frontend/render_data`, `bricks/content/*`, `bricks/body/attributes`, query filters) to the pages / elements
  / query types you own. Unscoped, they change every Bricks page, including cart and checkout.
- Load order: mu-plugin → plugins (snippet plugins run inside their plugin, e.g. on `setup_theme`) → child
  `functions.php` (before the parent). Bricks asks for tags / conditions / query types later (init, render), so any of
  these places works; registrations done on a late hook (e.g. `init:20`) may miss the builder lists – check there.
- A fatal in a mu-plugin takes down site and admin (recovery mode cannot pause mu-plugins); snippet plugins usually
  disable a failing snippet. Choose accordingly.
- **Errors in Bricks filters are silent:** Bricks catches them, nothing reaches `debug.log`, the frontend is empty or
  cut off, and CSS regeneration also aborts. After installing extension code, render **every** page it affects. To
  bisect, move the suspect element to a clean draft.
- Verify without a browser: set up `WP_Query` + postdata for the page, call `\Bricks\Frontend::render_data( $elements )`
  and count hook calls with a small tracer – faster than HTTP and shows fatals directly.

## Writing Bricks data outside the builder
- `update_post_meta()` on `_bricks_page_content_2` (and header / footer meta) by a user **without builder access** –
  e.g. WP-CLI without `--user` (user 0) – is **silently refused**: Bricks' `update_post_metadata` filter returns false,
  nothing is saved, no error. It looks as if only new keys were lost because the old data stays. Run as a builder
  user (`wp … --user=<admin login>`, or `wp_set_current_user()` in scripts) and read the value back.
- A builder user **without the code capability** gets elements filtered on save
  (`Helpers::security_check_elements_before_save`): Code / SVG code, query editor and new `{echo:…}` tags are removed or
  reverted, and all settings go through kses (see 06 for what that does to `<` / `>`).

## Custom element
- Register on `init` priority 11: `\Bricks\Elements::register_element( $file, $name, $class )`.
- `$css_selector`: every style control **without its own selector** – including generic `_padding`, `_typography`,
  `_gap` – targets this child selector, not the wrapper. If generic styles must hit the wrapper, leave `$css_selector`
  empty and put the child selector into your own controls' `css` rules.
- **`$scripts` run only in the builder** (after a re-render). On the frontend nothing calls them; `bricks.min.js` calls
  only its own functions by name. The Academy and the official `bricks:bricks-custom-elements` skill say they run on
  the frontend; the scripts hook page calls them "script handles" – both wrong for 2.4.6. Start your script yourself
  on `DOMContentLoaded` and guard against double binding.
- Nestable: `$nestable = true`, `get_nestable_children()` for defaults, `\Bricks\Frontend::render_children( $this )` in
  `render()`, `<bricks-element-children :element="element"/>` in the x-template.
- The element-type listing ability returns empty label / category / icon and `nestable:false` for every element (core
  and custom) in 2.4.6; the builder shows them correctly. Search custom elements by name.
- Select controls are not value-checked on save by Bricks: an invalid option ends up in your markup (`my-badge--nope`).
  Validate in `render()`.

## Controls on built-in elements
`bricks/elements/{name}/control_groups` and `/controls` add controls; output them in
`bricks/element/render_attributes` (`$attributes, $key, $element`; check `$element->name` and the `_root` key). Controls
with a `css` rule need no PHP.

## Custom dynamic tags – two methods
| | 3-filter method (Academy) | Provider class (`bricks/dynamic_data/register_providers`, not in the Academy; see `bricks:bricks-custom-dynamic-data-providers`) |
|---|---|---|
| Register | `bricks/dynamic_tags_list` | class `Bricks\Integrations\Dynamic_Data\Providers\Provider_<Key>` extends `Base`, `register_tags()` |
| Render | `bricks/dynamic_data/render_tag` (prio 20, 3 args) + `render_content` + `bricks/frontend/render_data` (your own regex) | `get_tag_value()` → `format_value_for_context()` |
| Built-in modifiers (`:upper`, `:link`) and `@fallback` | **no** – parse them yourself | yes |
| Query loop type | no | `loop_tags` + `set_loop_query()` / `set_loop_object()` |

- **Provider key: letters and digits only.** A hyphen (`my-lab`) is stored as-is but looked up normalised (`my_lab`):
  every page using the tag fatals (`get_tag_value() on null`).
  ```php
  add_filter( 'bricks/dynamic_data/register_providers', function ( $providers ) {
      require_once __DIR__ . '/provider-mylab.php'; // class Provider_Mylab extends Base
      $providers[] = 'mylab';                       // no hyphen, no underscore needed
      return $providers;
  } );
  ```
- 3-filter method traps: in a **template** the `$post` passed to `render_tag` is the template – resolve the shown item
  via `\Bricks\Helpers::get_template_setting( 'templatePreviewPostId', $post->ID )` or `get_the_ID()`. In a **loop** use
  `\Bricks\Query::is_any_looping()` + `get_loop_object()`; `get_loop_index()` is 0-based. Parse both `{tag:arg}` and
  `{tag @key:'value'}` (several pairs), handle `@fallback` yourself.
- `$context`: `text`, `image` (return an **array of attachment ids**), `link` (`esc_url`). Escape text with `esc_html`.
- Priorities seen: Bricks 10, Bricks Ultimate 15 – register yours at 20.
- `{loop_object_id}` is not a tag; use `{query_loop_index}` or your own tag.

## Custom query type – checklist
1. `bricks/setup/control_options` → add to `queryTypes`.
2. `bricks/query/run` → return the items of the **current page**; read the page with
   `\Bricks\Query::get_paged_query_var( $query->query_vars )` (custom types get no `paged`).
3. `bricks/query/loop_object`, `loop_object_id`, `loop_object_type` → stable id and a type name (`post` if post tags
   must work; then `setup_postdata`).
4. `bricks/query/result_count` (all items) and `bricks/query/result_max_num_pages`.
5. **The Pagination element draws nothing for custom types** (only post / user / term / api / array). Add
   `bricks/pagination/custom_logic` (return true for your type), `bricks/pagination/current_page`,
   `bricks/pagination/total_pages`.
6. With a pagination element on the page, `query/run` runs **twice** per request – cache expensive work.
7. Query filters do not apply to custom types.

## Form action
- List it: `bricks/elements/form/controls` → `$controls['actions']['options']['my_action']`; extra settings in your own
  control group with `required => ['actions', '=', 'my_action']`.
- Run it: `add_action( 'bricks/form/action/my_action', fn( $form ) … )`; use `get_settings()`, `get_fields()`,
  `get_post_id()`; report with `$form->set_result( [ 'action', 'type', 'message' ] )`.
- `bricks/form/validate` (`$errors, $form`): a non-empty array stops all actions. `bricks/form/response`
  (`$response, $form`) adds keys to the AJAX answer. Mail sender trap: see 07.

## Element conditions
`bricks/conditions/groups` (`name`, `label`), `bricks/conditions/options` (`key`, `group`, `label`, `compare`,
`value`), `bricks/conditions/result` (`$render_set, $key, $condition`) – only touch your own keys. Unknown keys hide
the element.

## Echo allowlist
`bricks/code/echo_function_names` receives the **called function name** (string) or an existing array; return an
array of allowed names. Casting the string to an array and appending your names allows everything – do not.

## Docs versus 2.4.6
- Hook pages exist for hooks 2.4.6 does not have (drafts / global-history retention, `keep_latest`, query-filter
  reindex and default value, section template `run_on_hook`, `dynamic_data/render_tag/{tag}`), without a version
  note. `filter_element/datepicker_date_format` is `datepicker_db_date_format` since 2.3.
- The nestable element `render_builder` example misses `?>` / `<?php`; query types and form actions have no developer
  page; `register_providers` is not in the Academy. Check the version before relying on a hook page.

## Own data provider: measured traps (2.5.1)
- **Tags inside data run.** Bricks parses the finished element HTML once more (`bricks/frontend/render_data`), so a product attribute or title that
  contains `{do_action:hook}` executes. `esc_html()` leaves braces alone: write `{` / `}` as `&#123;` / `&#125;` in element and tag output.
- **Archive, outside the loop:** `$this->post_id` of an element is the **term ID** and `get_the_ID()` the first post of the list. Both can hit a foreign
  product. Accept a page post only if `is_singular()` (or builder / AJAX / REST), else only the object of the running loop.
- **Inline `style` variables beat breakpoints and global classes** (their keys / CSS never reach `$settings`). Drop defaults with a class instead.
- **Extending `Providers\Base`** through `bricks/dynamic_data/register_providers` gives `@fallback`, `:plain` etc. for free; the 3-filter method does not.
- In a product list `wc_get_product_terms()` costs one query per attribute although WP_Query primed the terms: use `get_object_term_cache()` first.
- Same element id in two test trees = the first query's result is reused; give every loop its own id.
