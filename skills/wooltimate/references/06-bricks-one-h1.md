# One h1 per page on Bricks (recipe)

**When:** a page shows two `<h1>` (an SEO audit or your own check says so), or before handing over a page with its own
hero heading.

## Find the source
1. Count and name them in the real HTML of the published page: every `<h1 …>` with its class. The class tells which
   element / template prints it.
2. `preview-render` / `bricks-outline` list the templates that draw on the page (`templates_on_page`); a double h1 shows
   as `h1_in_template` with the template id. Common sources:
   - a **content template** (Page / Single) that wraps the page and has its own title heading;
   - a **hooked section template** (e.g. breadcrumbs + title rendered after the header) – it does not appear in the
     page's own tree, only in `theme-layout-sources {"id": <page>}`;
   - in product grids `product-title`, whose default tag is **h1** – set `{"tag": "h3"}` (h2 for a section title).
3. Find the template: `content-list {"post_type": "bricks_template", "search": "<part of the class or label>"}`, then
   read its conditions with `bricks/get-template` (look at `hookName` and the condition rows).

## Fix
- Prefer **excluding your page** from the template over deleting the template's heading:
  `bricks/set-template-conditions` replaces the **whole** condition array – send every existing row plus one new row
  `{"main": "ids", "ids": [<page id>], "exclude": true}`.
- Rows you have read go back as they are on plugin 1.2.0+: Wooltimate AI makes `ids` integers, and drops each row's `id`
  where Bricks does not take it (`input_notes` says so). Bricks 2.5.1+ takes the `id` and it stays (plugin 1.2.14+). On
  a plugin older than 1.2.0 do that yourself: the read shape is refused ("id is not a valid property").
- Template conditions decide what visitors see: the write goes through `wooltimate-destroy` (undoable), show the
  person the before / after rows first.
- Re-count the h1s on the published page.
