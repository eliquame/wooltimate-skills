# 11 – Working on Bricks through Wooltimate AI

Measured with Wooltimate AI 1.0.0 (and its release candidates) on Bricks 2.4.6, connection level `full`, role
`wooltimate_agent` (builder rights, **not** admin), 2026-12. Re-check against the plugin's own guide
(`wooltimate-context`) after an upgrade – several items below are reported for fixing.

## Gateways and the call pattern
- 8 gateway tools: `wooltimate-context` (once per session), `wooltimate-find` (exact tool names), `wooltimate-describe`
  (schemas), `wooltimate-read`, `wooltimate-write`, `wooltimate-destroy`, `wooltimate-changes`, `wooltimate-undo`.
  Run: `{"tool":"<name>","input":{…}}`; several reads in one `calls` batch.
- `dry_run` is a **gateway** parameter (next to `tool` / `input`), not part of `input`. The bridged Bricks abilities'
  own `dryRun` is not bridged. For element adds the dry run only echoes input; `bricks/batch-update-elements` does run a
  Bricks check.
- Undoable writes run immediately; `confirmation_required` comes back for risky / irreversible steps – show the preview,
  then repeat the identical call with `confirm_token`.
- Parameter names differ: `bricks/*` use `postId`, `perPage`, `elementName` (schema), `componentId`, `popupId`, `style`
  (theme style id); `wooltimate/bricks-outline` uses `id`, `per_page`, `max_depth`, `element`.

## Best tools for Bricks work
| Task | Tool | Why |
|---|---|---|
| Overview of a page / template | `wooltimate/bricks-outline` | compact tree with loop type, `condition_keys`, `interaction_types`, lint (`unknown_global_class`); grows slower than the raw tree |
| Change one setting | `bricks/update-element` or `bricks/batch-update-elements` | ~150 B in, field-level undo, no whole-tree overwrite (~5–50x cheaper than re-sending the tree) |
| Element keys | `bricks/get-element-schema {elementName, controlKeys:[…]}` | full schemas are 10–70 KB (filter element >40 KB) and get "skipped" in batches; `missingControlKeys` flags bad keys |
| Find tags | `wooltimate/bricks-dynamic-tag-find {query}` | 1 call / ~1.6 KB versus ~15 paged calls / ~40 KB of the raw tag list; finds custom and ACF sub-field tags |
| Loop types | `bricks/list-query-loop-types` | includes custom and ACF types |
| Class / variable names → ids | `wooltimate/bricks-resolve`, `wooltimate/bricks-class-find {name}` | suggests similar names |
| Design debt overview | `wooltimate/design-profile {section:"findings"}` | ~6 KB; do not start with the unfiltered Bricks design audit (~300 KB) |
| Which header / footer / single template applies | `wooltimate/theme-layout-sources` | `fits` / `applies` / `why_not`; does **not** list `wc_*` templates – check `bricks/list-templates {type}` |
| Filters on a page | `bricks/list-query-filters {postId}`, `bricks/get-filter-element` | wrong `filterQueryId` visible at once |
| Move an element | `wooltimate/bricks-element-move` | undoable |
| Hooks loaded, from which file | `diag-hooks <hook>` | proves custom code is active |

## Admin-only (the agent role is refused – ask a site admin)
Bricks global settings (`bricks/set-global-settings`, incl. query filters, Woo v2 elements, `cssLoading`, components in
block editor), global variables and categories, `bricks/reindex-filters`, CSS regeneration, the raw element tree
readers (`bricks/get-page-elements`, `get-page-structure`, `get-template`, `list-revisions`), the Woo setup wizard
abilities, enabling custom breakpoints, and **publishing** (pages, templates, coupons stay drafts). Consequences: query
filter URLs and popups cannot be fully tested by the agent alone; use `bricks-outline` instead of the raw tree.

## Validation runs after the confirm token (plan for it)
- High-risk Bricks writes return `confirmation_required` first; invalid input (5-character ids, unknown keys such as
  `_gap` on a block – use `_columnGap` / `_rowGap` / `_gridGap`) is rejected only **after** the token is spent, one
  error per round. A 29 KB checkout tree took 4 failed rounds (~175 KB sent).
- Before the first send: check ids (6 chars), compare every element's keys with `get-element-schema`, strip what the
  code guard refuses (below), rewrite conditions to `==` / `!=`. With that, a 28 KB tree passed first time.
- Risk class depends on packaging, not content: the same tree in one call was "high", split into frame + children
  (`parentId`) every call was a plain write. Send big trees in pieces (also avoids client-side failure around 26 KB).
- Put `_conditions` in a separate small batch after the tree; it is easy to verify and undo.

## Code and outgoing guards (refused regardless of Bricks' own allowlists)
- `{echo:…}` (even if on `bricks/code/echo_function_names`), `{do_action:…}` (Woo v2 presets rely on it – see 05 for what
  is lost), raw `<a href="{woo_url:…}">` in text, Code / shortcode elements, the query editor, the "JavaScript
  (Function)" interaction.
- Square brackets read as shortcodes: `[data-x]` selectors in `targetSelector`, `[…]` in component descriptions,
  headings or snippet titles. Use classes and plain text.
- Dynamic image / gallery / link values as component instance properties (Bricks' code-key list) – see 01.
- Form actions and their settings (`actions`, `emailTo`, `redirect`, even a custom text control of a custom action) are
  `bricks_outgoing_refused` – the owner sets them in the builder.
- ACF field groups with a user-form / user-role-only location group are refused – create user fields in wp-admin.

## Silent acceptance (check yourself)
- Unknown condition keys (element then hidden), invalid select values, non-existent global class ids, `filterTermExclude`
  as plain numbers, filter-search keys put on the loop, malformed `tax_query` – all saved without error.
- `batch-update-elements` deep-merges nested objects (`query`): omitted nested keys stay; set them to `null` to remove.
- `verified:false` "requested N, actual N+k" after slot content is a false alarm (slot children live under the instance).

## `preview-render` limits
Does **not** render: component instances and component blocks, custom elements, custom / user / array / ACF loops,
Bricks Ultimate elements, Woo product elements in templates (empty without warning), cart elements (`left_out`). It
renders the page in its own context (template tags for ACF / Woo come out empty – check with a real item), flags
intentional `:raw` as unresolved, shows pagination links pointing at the REST URL, and reports `render_error` without
message or element id. Interactions and JS are not run. For these, verify on the published page (HTTP) or in the
builder; `{query_results_count:<loop id>}` in a heading is a cheap loop check.

## Read-helper caveats
- `bricks-resolve` and `design-profile` report palette-defined variables (`raw:"--x"`) as undefined / missing – false;
  Bricks prints them in `:root`.
- `design-profile` usage counts ignore drafts; its token suggestions match by value, not role (dark-mode colours).
- `bricks-resolve` flags `brxe-container` / `brxe-button` as missing classes – they are native markers.
- `bricks_notes` / `wooltimate_notes` claiming `_rowGap` / `_direction` need `_display:flex` on a block / container are
  false (both default to flex); `_alignSelf` depends on the parent.
- `diag-plugin-load` measures page views only, not REST / AJAX filter requests.

## Undo and change log
- Field-level undo keeps later edits by others. Exceptions: undoing a pseudo-class addition removes it **without** the
  Bricks guard and silently drops CSS that uses it; `bricks/set-breakpoints` gets no change id (not undoable); order
  status changes are not undoable (customer e-mails are held for approval); previews may still receive change ids.
- `wooltimate-changes` with a large `per_page` can return `response_too_large` – page smaller.

## Code snippets (custom tags, query types, conditions)
- `wooltimate/code-snippet-propose` with target `auto` (snippet plugin) gives (PHP: after the person's yes) a test load + undo; on non-admin
  connections everything goes to the admin approval queue. `verified:true` proves the file / record exists, not that it
  runs – confirm with `diag-hooks` and a render.
