# Surveying a shop: order, blind spots, findings to report

**When to read:** a first look at an unknown WooCommerce site (often a copy of a live shop), a "what is wrong with this
shop" request, or a report you will hand over. The tool order of a general audit is guide `audit`; the `diag-*`
inputs are guide `diagnostics`; one plugin in depth is guide `plugin-audit`. This file adds what a shop survey taught.

## Order of a shop survey
1. **Environment:** `wooltimate-context`, `diag-snapshot`, `diag-environment`, `diag-wc-features` (HPOS, sync).
2. **What else talks to the site:** `abilities-list`, `mcp-servers`, `integrations-audit` – vendor MCP servers and
   public abilities that write outside Wooltimate AI.
3. **Data:** catalogue (attributes → category tree → product gaps → image alt), then checkout / shipping / payment,
   then forms, SMTP, SEO.
4. **Admin tools and builders:** theme options, Elementor / Bricks templates, header / footer sources
   (`theme-layout-sources`).
5. **Measure:** autoload, cron / Action Scheduler, logs, page weight (`references/17`).
6. **Re-measure after any update** before writing the report.
Let each step's output decide the next; do not re-run a step "to be sure".

## Claims that turn out wrong
- **Stale numbers:** a page-weight or count measured before a WooCommerce / plugin update can be gone after it. Every
  number in a report carries date + version; an older report's finding is "check again", not a fact.
- **False "missing":** "the plugin registers no ability" (it registered through another plugin's filter), "the SEO
  plugin crashes on empty input" (it was a `vendor_forbidden` refusal). Claim an absence only from two independent
  sources: the inventory **and** a real call / dry run.
- `likely_owner` from an option prefix is a guess (prefix ≠ slug) – write "probably".
- "Every module of plugin X is on" – read the plugin's settings (`diag-plugin-settings`), never trust the statement.

## What the MCP cannot see
- **Vendor MCP servers** (SEO, forms, builder, WooCommerce's own) next to Wooltimate AI: their writes have no Wooltimate AI
  log or undo. The survey reads only.
- **Front-end-only hooks:** popups, side carts, mobile bars hook on `wp` – a REST request never runs them, so
  `diag-hooks` misses them. Judge front-end output from the page HTML.
- **Theme options and preset conditions** without an adapter, values in the database the tools do not read: infer from
  the page HTML, the theme's public JS config object, cron / CPT lists and `diag-plugin-data` sizes – and label it
  "inferred".
- **Looking writes:** a plain GET of a product page can write (view counters, "recently viewed" cookies and meta) – not
  undoable through MCP. Fetch each page once, list what the visit may have written, never loop downloads. Admin
  URLs, `?action=` URLs and feed / export addresses are never opened (guide `plugin-audit`).

## Sideways scroll and before / after pictures (a browser, not the MCP)
The MCP does not lay a page out. In a browser the person allowed:
- At several widths (375, 768, 1025, 1440 px) list the elements whose right edge passes the window. One "sideways scroll"
  often has several causes, some at one breakpoint only; an element can stick out of its card without any scrollbar.
- Fix each cause on its own, then run the same measurement again: nothing left over.
- For a change the person should see, take the same pages at the same widths before and after, side by side.

## A local copy with real customer data
- The copy usually has `DISABLE_WP_CRON` and a stopped queue holding hundreds of pending jobs: delayed customer
  e-mails, carrier tracking calls, WooCommerce database update steps.
- **Never start cron, call `wp-cron.php`, run the queue or the WooCommerce database update there.** Real customers
  would get e-mails and outside services would get calls. First a mail catcher or a mail block (the person or a
  developer decides), then anything else. `diag-schedule` only reads.
- A stopped cron also explains piles of expired transients (the daily clean-up never ran) – report the link, do not
  clean.
- A security mu-plugin on the copy (e.g. one that locks public AJAX) changes what you measure: name it in the report
  and say the state was "locked".

## Leftovers and noise
- **Disabled modules leave things behind:** a theme / plugin module switched off keeps its cron events (abandoned cart,
  price watch, review reminder), tables, post / term / user meta. Inventory with `diag-schedule` + `diag-db-overview`;
  removal is the person's decision (may be personal data).
- **Autoload noise:** hundreds of 1 – 2 byte options (per-attribute settings) fill the "largest" list. Group by
  prefix (count + total size); the real cost is a few large serialized options (a theme's prebuilt CSS per preset, an
  image optimiser's log, an admin-menu editor's data, `rewrite_rules`, attribute taxonomy transients). Autoload is
  changed in the owning plugin's settings, not by a write here.
- Unused global attributes (`product_count: 0`) cost front-end queries and a large transient – cleaning them is a
  permanent delete: the person decides.
- A WooCommerce "recently viewed" tracker plus a theme's own one both set cookies on every product view and make page
  caching harder – `diag-hooks {"hook": "template_redirect"}`.

## Child theme and theme options
- **Silently missing child-theme code:** a `require` behind `file_exists()` skips a missing file without a word; the
  feature (a block renderer, a template part) just stops – and can explain an unrelated-looking symptom. Check that
  every included file exists; report the gap.
- A child theme that moves a hook may print nothing because the data now comes from elsewhere (e.g. a native brand
  taxonomy) – confirm the marker in the page HTML.
- **Theme option arrays:** many themes sanitize the **whole** option array on save – a partial write resets the keys you
  did not send to defaults. Read the full array, change one key, write the full array, keep a snapshot; keep preset
  sub-arrays.
- Themes that compile CSS to a file regenerate it only on an admin save; an option written another way leaves the old
  CSS (the status still says "valid"). Tell the person to save the theme settings once, or check the CSS link.
- Debug lines from custom code on every render fill `debug.log`; a debug log inside the web root is downloadable.
  Report both (`diag-launch`, `diag-error-log {"search": "<prefix>"}`). A fatal from Wooltimate AI's own sandbox test
  load is logged under the theme's name – ignore lines whose path names the sandbox.

## Privacy and security findings to report (high level)
Report what, where and who fixes it; never values, never how to abuse it.
| Finding | What to check | Report |
|---|---|---|
| Visitor IP stored in post meta by a counter | a meta key with a different value on every product, written on page view | a write on every GET + personal data; switch the counter off or to a non-IP mode, clean the meta, update the privacy notice (`meta-get` hides such keys – `hidden_keys`) |
| Customer e-mails in an option or custom table (wishlist, price alert, unsubscribe) | large non-autoloaded options, plugin tables | counts only; the theme / plugin has no privacy export / erase hook – the person decides |
| Anonymous AJAX / REST | `wp_ajax_nopriv_*` handlers and routes with `permission_callback` returning true in theme / framework plugins | list them; the vendor fixes, a temporary mu-plugin can close one (developer) |
| Public import / export folders | listing / download of the import-export folders under uploads | server rule or moving the files |
| CSV formula injection | exported CSV cells starting with `=`, `+`, `-`, `@` | the export should prefix such cells with `'` |
| Spoofable client IP | logging / rate limits trusting `X-Forwarded-For` without a trusted proxy | only the proxy's header counts |
| Secrets in plain options | API keys / licences autoloaded | "exists", never the value |
| Mail / debug logs | full bodies, customer data | counts and types only |
| Outdated vendor code with known issues | builder / add-on / field plugin versions | name the plugin and that an update is due; no detail |

Report format: guide `audit` (chapter `report`) and `plugin-audit` (the three lists).

## Read-only helpers added in 1.2.1 (all read, no personal data)
| Question | Tool | Notes |
|---|---|---|
| Can a visitor download import / export files, dumps, logs from uploads? | `uploads-exposure-scan {"folder"?, "include_media_years"?}` | local scan, no web request, no file content; per folder: count, size, age, risky types, protected by `.htaccess` deny or only an index file; `blocked_if_apache` = the rule counts only on Apache |
| Which forms exist, do they store submissions? | `forms-status {"plugin"?, "per_page"?, "page"?}` | Fluent Forms, Gravity Forms, WPForms, Contact Form 7: id, title, status, counts (unread, spam, trashed, newest) – never field values, IP or e-mail; CF7 stores nothing |
| Did WP All Import create this item? | `import-origin {"ids": [...]}` or `{"import_id"}` | import id, name, source kind, last run, counts; the source record id masked; works with the plugin off. Saved imports: `allimport-list` |
| WP Grid Builder grids, cards, facets, facet index, where placed | `wpgb-inventory {"limit"?, "placements"?}` | also shows what an uninstalled plugin left behind |
| Theme / plugin option not readable by `option-get` | `option-get` with no `names` | the answer lists `allowed` and `candidates` (names of stored options of the active theme and plugins); an administrator ticks them in wp-admin (Wooltimate AI → Permissions → Other plugins) – only then readable; values stay masked |

## wp-config.php constants (1.2.3)
A plugin switch that exists only as a constant (e.g. FastPixel's `FASTPIXEL_DISABLE_BOT_BYPASS`): read it with
`wp-config-constants-get {"names": [...]}`; change it only with `wp-config-constant-set` (destroy gateway, always one
yes, an administrator's own full connection, the admin switch "The AI may change simple settings in wp-config.php" on Permissions → Code writing). Switch off →
give the person the exact line and the file-manager steps (guide `diagnostics`, chapter `wp-config`). Never edit
wp-config.php through a browser, a hosting panel or another tool. The admin switch is **off by default**; a constant
that holds a secret, an address / host or a protection (debug / security / DB / salts) is refused outright.

## Settings and data: the tools, not wp-admin
- A plugin's setting or stored data: `diag-plugin-settings`, `diag-plugin-data`; where a hook or string lives:
  `diag-code-search`. Never open wp-admin or ask for a screenshot of a settings screen first.
- A diagnostic answers `null` / adapter missing: write it into the report as "not readable from here" – do not switch
  to a browser.
- Many catalogue corrections of different kinds (attributes, categories, statuses): one `calls` batch under one yes
  (`11-tool-traps-and-error-codes.md`), not item by item.
