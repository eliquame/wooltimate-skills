# 03 – Query loops and query filters (measured)

Measured on Bricks 2.4.6, WordPress 7.1, WooCommerce 11.3, ACF PRO 6.8 (2026-12). Read `bricks:bricks-query-loops`,
`bricks:bricks-global-queries` and `bricks:bricks-query-filters` first.

## Loop settings that are easy to get wrong
- `tax_query` takes **strings** `"taxonomy::term_id"` (`["product_cat::16"]`); several = OR; exclude with
  `tax_query_not`. WP-style row objects are **silently dropped** and the loop runs **unfiltered** (no error). For
  slugs / operators use `tax_query_advanced:[{taxonomy, field:"slug", terms:"a,b", operator:"IN", include_children:true}]`
  (`terms` is a comma string; tags allowed).
- Element `query` uses `post_type` (array). Some descriptions of global queries show `postType`; the loop runtime uses
  `post_type`.
- Bricks adds `post_status: publish` and a `product_visibility NOT IN` tax query to product loops: hidden or
  search-only products drop out. Visible in the output's `data-query-vars`.
- `offset` subtracts from the result set (1 match + offset 1 = empty loop). `meta_query` rows need an `id`.
- Order by an ACF number: `orderby:"meta_value_num", meta_key:"<field>"`.
- User loop: `objectType:"user", role:[…], number`. Array loop: `objectType:"array", arrayEditor:"<JSON string>"`,
  items via `{query_array @key:'name'}`.
- Global query reference on an element: `query:{id:"<query id>", objectType:"post"}`. Deleting a global query does not
  unlink elements – replace the references first.
- The PHP query editor (`useQueryEditor` / `queryEditor`) needs code-execution rights. Code-free alternative: a
  scoped `bricks/posts/query_vars` filter. **`post_type` must stay an array there** – a string makes Bricks'
  `in_array()` throw a TypeError; the page renders empty and CSS regeneration aborts, with nothing in `debug.log`.
- Do not feed a dynamic list into `post__in` as a string (TypeError) – use a custom query type or the query-vars filter.
- Put the grid on the **loop's parent**, not on the loop element. Loop elements must not carry a custom `_cssId`
  (every item gets the same id).
- One main archive loop per page; other loops need "Disable query merge".
- Caching / optimisation plugins that strip the loop markers (`data-brx-loop-start`) break AJAX loops and filters.

## Query filters – setup traps
- **Filter tables are created only on `admin_init`** (8-hour transient check). If `enableQueryFilters` is set by import,
  WP-CLI, Abilities or MCP, the three `bricks_filters_*` tables do not exist and filters **silently do nothing**. Fix:
  one wp-admin page load by an administrator. Then **re-save each filter page** (any harmless change): the element
  table is filled on save and the index is built from it.
- URL parameters are read **only on published host pages**. On a draft / preview `?name=value` is ignored; AJAX
  filtering still works.
- The index follows product changes immediately (price, ACF value, undo); no need to wait for the indexer cron.
  **A full rebuild is different** (Bricks 2.5, `reindex-filters`, admin-only): it is queued and processed by the
  `bricks_indexer` cron (5 min) or admin-ajax – with ~700 products and 15 filters it took hours. Meanwhile checkbox
  filters render **no options** and a price range shows 0–100. Before handover check the HTML for
  `<input type="checkbox">`; if missing, the index is still building.
- `filterGroupLabel` is not a control of `filter-search` / `filter-range` (2.5) – put a separate text label above them.
- `filterQueryId` = the **loop element's** 6-character id, not a global query id. Give the loop your own id so loop,
  filters, pagination and result summary can be created in one write.
- `filterQueryId` cannot target the main query (`excludeMainQuery`); on archives add your own loop.

## Filter setting keys (measured)
| Need | Keys |
|---|---|
| Include / exclude terms | `filterTermInclude` / `filterTermExclude: ["product_cat::17"]` – plain ids are saved but **ignored** |
| Custom search criteria | on the **filter-search element**, not the loop: `searchCriteriaCustom:true`, `useWeightScore`, `searchPostFields` + `searchPostQuery:["title"]`, `searchPostMeta` + `searchPostMetaKeys:[{metaKey, weightScore}]` (term / user: `searchTerm*`, `searchUser*`) |
| Custom labels | `labelMapping:"custom"` + `customLabelMapping:[{optionMetaValue, optionLabel}]` (customField / wpField / wcField; **not** `wcRating`) |
| Show more / less | `limitOptions`, `showMoreText:"More (%number%)"`, `showLessText` |
| Child indent | `filterChildIndentation:"» "` (repeated per depth in select) |
| Multi-select AND | `choicesJs:true, enableMultiple:true, filterMultiLogic:"AND"` |
| Apply on submit | every filter `filterApplyOn:"submit"` + `filter-submit` with `filterButtonType:"apply"`; reset: `"reset"` |
| Woo fields | `filterSource:"wcField"`, `wcPrice` (range), `wcOnSale`, `wcInStock`, `wcFeatured`, `wcProductType`, `wcRating` |
| Sort / per page | `filterAction:"sort"` + `sortOptions:[{optionLabel, optionSource, optionOrder}]`; `filterAction:"per_page"` |
| ACF field | `filterSource:"customField"`, `sourceFieldType:"post"`, `customFieldKey` – options show the **raw** stored value |
| Readable URL | `filterNiceName` (default `brx_<elementId>`) |

## URL format (links from menus, campaigns)
- One value `?colour=black`; several **`?colour[]=black&colour[]=blue`** (the comma form returns 0 – undocumented).
- Range `?price[]=20000&price[]=60000`; date range `?date=2026-01-01,2026-06-30` (comma form here).
- Sort `?sort=_price_ASC`; per page `?per_page=2`; page 2 `/page/2/?per_page=2`. Reload keeps the state.
- Live search (`is_live_search`) does not update the URL.

## Behaviour worth knowing
- Different filters combine with AND; values of one checkbox with OR. Price uses the active (sale) price.
- Hierarchical + auto-check children: the parent count is direct assignments only; with no direct products the
  parent is shown **disabled** although selecting it works.
- Option counts fall back to the **whole index** (all post types, drafts included) when the target query yields no
  object ids – options like `b (1)` that lead to an empty result.
- Reset with `hideOnNoFilter` is only disabled (`.brx-no-active-filter`), not hidden (docs say hidden).
- Woo field labels (`wcProductType`, `wcRating`) are not translated and contain direction-mark characters; use custom
  labels for product type (custom labels do not work for rating).
- Search + Enter redirect appends the source page's whole query string to the target URL.
- Datepicker with time uses a 12-hour picker even on 24-hour locales.
- **Two filtered loops on one page:** filtering loop B rewrites the URL with B's parameters only, so loop A's state is
  lost on reload or share. Prefer one filtered loop per page.
- Query filters work on post / term / user loops, not on custom query types.

## Pagination, load more, empty state
- Pagination `queryId:"<loop id>", ajax:true`. Load more: a button interaction
  `{trigger:"click", action:"loadMore", loadMoreQuery:"<loop element id>"}`; the loop needs `posts_per_page`.
- Hide a section when the loop is empty: condition on the non-loop parent
  `{key:"dynamic_data", dynamic_data:"{query_results_count:<loop id>}", compare:"!=", value:"0"}`. Use `!=`, not `>`
  (see 06). It is not re-evaluated after AJAX filtering.

## Cost
- 15 filters + one product loop: about +47 queries and +48 ms per page view versus a plain page (option building and
  an index check per view). Every AJAX filter response is 21–24 KB (rendered loop + all filter states).
