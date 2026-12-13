# JetEngine (CPT, meta, listings, Query Builder) under Bricks and Gutenberg

**When to read:** the site runs JetEngine and the task shows its data (events, people, listings), builds a loop on it, or
asks to create a post type, meta box, taxonomy or relation. Storage notes: `references/15-vendor-plugins.md`. Measured
with JetEngine 3.9 on Wooltimate AI 1.2.1 and 1.2.2; names below (`event`, `ev_date`) are examples.

## What the tools do today
| Task | Works through the tools? | How |
|---|---|---|
| List / read items of a JetEngine post type | yes | `content-list {"post_type":"event"}`; `meta-get {"id":21}` (a JetEngine date field comes back as a timestamp string) |
| Find the Bricks tag of a meta field | yes | `bricks-dynamic-tag-find {"query":"ev_venue"}` -> `{je_event_ev_venue}` (pattern `je_<post type>_<field>`) |
| Build a Query Builder loop in Bricks | yes | see below |
| See what exists (post types, taxonomies, meta boxes, relations, queries, options pages) | yes (1.2.2) | `jet-inventory {"kind":"all"}`: slugs, fields, counts, query types, and the create routes with their profiles |
| **Create** a post type, taxonomy, meta box, relation, Query Builder query | yes (1.2.2) | `rest-write` (destroy gateway) on the profiled route – see "Creating definitions" below; undoable (the whole definition store comes back) |
| Change or delete an existing definition, options page, CCT, listing | **no** | As of 1.2.2 not possible through the tools (JetEngine's edit routes reset every group you leave out; delete may drop stored values). Tell the person to do it in JetEngine's screens |
| Read or write relations between items | **no** | relations are stored separately, not as post meta: `meta-get` does not see them, `bricks-dynamic-tag-find "relation"` finds nothing |
| Create a Gutenberg listing item | **no** | `content-draft-create` refuses the `jet-engine` post type (`wooltimate_type_not_writable`) – create it in JetEngine's screen |

`wooltimate-find "jetengine"` -> `jet-inventory`; the block names come from `block-types {"search":"jet"}`.
`rest-routes-list {"namespace":"jet-engine/v2"}` shows each profiled route's `profile` (groups, required, example).

## Creating definitions (1.2.2)
Through `wooltimate-destroy` -> `rest-write` with `method:"POST"`; JetEngine's own handlers run (it needs a user with
`manage_options` – an agent without it gets `rest_forbidden`). Only the groups below are accepted (closed schema): no HTML
meta field, no custom storage, no SQL query type. Answer `success:false` -> `wooltimate_rest_failed` with JetEngine's
notice. Undo = `wooltimate-undo` (the store is put back whole; the rewrite rules are rebuilt).
```json
{"path":"/jet-engine/v2/add-post-type","params":{"general_settings":{"name":"Events","slug":"event"},
 "labels":{"singular_name":"Event"},"advanced_settings":{"public":true,"has_archive":true,"show_in_rest":true,
 "supports":["title","editor","thumbnail"]},"meta_fields":[{"title":"Date","name":"ev_date","type":"date","is_timestamp":true}]}}
{"path":"/jet-engine/v2/add-taxonomy","params":{"general_settings":{"name":"Event categories","slug":"event_category",
 "object_type":["event"]},"advanced_settings":{"hierarchical":true,"show_in_rest":true}}}
{"path":"/jet-engine/v2/add-meta-box","params":{"general_settings":{"name":"Event details","object_type":"post",
 "allowed_post_type":["event"]},"meta_fields":[{"title":"Venue","name":"ev_venue","type":"text"}]}}
{"path":"/jet-engine/v2/add-relation","params":{"args":{"name":"Events to performers","parent_object":"posts::event",
 "child_object":"posts::performer","type":"many_to_many","parent_control":true,"child_control":true}}}
{"path":"/jet-engine/v2/add-query","params":{"general_settings":{"name":"Upcoming events","query_type":"posts",
 "posts":{"post_type":["event"],"post_status":["publish"],"posts_per_page":6,
 "meta_query":[{"key":"ev_date","compare":">=","value":"now","type":"TIMESTAMP"}]}}}}
```
The answer's `item_id` is the new id (a query's id goes into `jet_engine_query_builder_id` below). Then check: the post
type's archive / a new item on the front end, the field in `bricks-dynamic-tag-find`.

## Bricks: a Query Builder loop (works)
Create the query first (`add-query` above, or the person in JetEngine), then:
```json
{"name":"block","settings":{"hasLoop":true,"query":{"objectType":"jet_engine_query_builder"},"jet_engine_query_builder_id":4},
 "children":[{"name":"heading","settings":{"text":"{post_title}","tag":"h3","link":{"type":"meta","dynamicData":"{post_url}"}}},
  {"name":"text-basic","settings":{"text":"Venue: {je_event_ev_venue}"}},
  {"name":"text-basic","settings":{"text":"Date: {je_event_ev_date}"}}]}
```
Written with `bricks/create-post` / `bricks/add-element`. **`jet_engine_query_builder_id` is a setting of the element
itself, not a key inside `query`.** A JetEngine date field marked as timestamp prints as a formatted date on the front end;
inside a BricksExtras countdown (`references/24-bricks-addons.md`) the same tag resolves to a date string.
Check on the published page (`check_live` or a fetch): `preview-render` does not render loops.

## Query Builder: upcoming events only
The "future" filter must be a meta query on the date field:
`{"key":"ev_date","compare":">=","value":"now","type":"TIMESTAMP"}` – with `TIMESTAMP`, JetEngine converts `now` with
`strtotime()` and compares numerically. `value:"%current_time%"` is not a JetEngine macro: the list silently includes past
events. Order by the same meta key (numeric). Read the loop back on the front end and count the cards.

## Relations in a loop
`query.jet_engine_relation` is not a key Bricks or WordPress reads (`wooltimate_notes` says so) – the loop then shows
every item. A relation-based list needs a Query Builder query that uses the relation; build it in JetEngine, then use the
loop above. Not measured: reading related items from a Bricks tag.

## Gutenberg: a listing grid (works once the listing item exists)
- Block names: `jet-engine/listing-grid`, `dynamic-field`, `dynamic-image`, `dynamic-link`, `dynamic-meta`,
  `dynamic-repeater` (see `block-types`).
- Place the grid with `block-insert`: `<!-- wp:jet-engine/listing-grid {"lisitng_id":"53","columns":3,"posts_num":6} /-->`.
  **The attribute is spelled `lisitng_id`** (a typo in the plugin; it is correct as written).
- A listing item's content is dynamic-field blocks, e.g. `<!-- wp:jet-engine/dynamic-field {"dynamic_field_source":"object","dynamic_field_post_object":"post_title"} /-->`
  and `<!-- wp:jet-engine/dynamic-link {"dynamic_link_source":"_permalink","link_label":"More"} /-->`.
- Verify on the front end (count `jet-listing-grid__item`). A 404 on the page is usually the slug (`content-get` shows
  the real one), not the listing.

## Traps
- A write that needs `manage_options` inside JetEngine's data classes returns nothing when run without that capability.
- After a meta write the JetSmartFilters index may be stale (see `15`).
- Not measured: Query Builder loops filtered by WP Grid Builder (`references/24-bricks-addons.md`), CCT items.
