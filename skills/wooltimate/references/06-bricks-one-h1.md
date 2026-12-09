# One h1 per page on Bricks (recipe)

**When:** a page shows two `<h1>` (an SEO audit or your own check says so), or before handing over a page with its own
hero heading.

## Find the source
1. Count and name them in the real HTML of the published page: every `<h1 …>` with its class. The class tells which
   element / template prints it.
2. Common sources:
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
- When you send back rows you have read: **remove each row's `id` field** and send `ids` as **integers** – the read
  shape (`id` per row, `ids` as strings) is refused by the write ("id is not a valid property").
- Template conditions decide what visitors see: the write goes through `wooltimate-destroy` (undoable), show the
  person the before / after rows first.
- Re-count the h1s on the published page.
