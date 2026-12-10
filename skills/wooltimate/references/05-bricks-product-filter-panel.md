# Product filter panel on Bricks 2.5 (recipe)

**When:** a shop list needs a full filter panel (search, category tree, brand, attributes, price, rating, stock, sale,
sort, per page, active chips, reset, AJAX pagination). The key table is in the plugin guide `bricks#filters` – read it
first; this file adds the panel layout, the 2.5 keys and the index trap.

## Build
1. The product loop has **your own id** (`bricks/add-element`); every filter's `filterQueryId` is that id.
2. One panel block; per group `block` (class e.g. `shop-filter__group`) > `heading` (`shop-filter__title`) > the filter.
3. Filters:
   - `filter-search`
   - `filter-checkbox` category with `filterHierarchical: true` + `filterHierarchyCollapsible: true`; brand
     (`product_brand`); attributes `pa_*` (colour, size, energy class: `displayMode: "button"` looks like chips)
   - `filter-range` `wcField: "wcPrice"`
   - `filter-radio` rating `wcField: "wcRating"`, or an ACF number field (`filterSource: "customField"`,
     `customFieldKey`, `labelMapping: "custom"`)
   - `wcInStock` (radio), `wcOnSale` / `wcFeatured` (checkbox)
   - `filter-select` for sort and per page; its empty option text is `placeholder`
   - `filter-active-filters`, `filter-submit {"filterButtonType": "reset"}`, `pagination {"queryId", "ajax": true}`
   - result count: a text with `{query_results_count:<loop id>}`
4. `filterNiceName` on each filter (`_sale`, `_size`, `_price`) gives short, shareable URLs.
5. Mobile: the listing grid goes to one column below the landscape-phone breakpoint; an off-canvas panel is the next
   step (guide `bricks#filters`: one filter set, toggled by a state class).

## Traps (measured)
- `filterGroupLabel` is refused on `filter-search` and `filter-range` – put a separate `text-basic` label above them
  (the refusal lists the filters that take it).
- **The filter index.** After many product changes or new filters the index is rebuilt with `bricks/reindex-filters`
  (administrator-only – the agent role is refused; the person uses Bricks → Settings → Query filters). The rebuild runs
  in the background (WP-Cron / admin requests): on a catalogue of several hundred products with ~15 filters it took
  **hours**. Until it finishes, checkbox filters render **empty** and a price range shows 0–100.
- Read `wooltimate/bricks-filter-index-status` instead of waiting blind: `indexing` (jobs with a percentage), `queued`
  (the 5-minute cron carries it), `stalled` (WP-Cron / "Continue index job" in Bricks), `complete`.
- Before you hand the page over, look at the rendered HTML: there must be `<input type="checkbox">` options in each
  checkbox filter. If there are none, tell the person the index is still building (or has not been started) – do not
  rebuild the filters.
- Small, incremental changes (one price, one ACF value) are indexed at once; only full rebuilds wait for the queue.
