# Changelog

Each release of this repository is a tagged version (`vX.Y.Z`) and follows the Wooltimate AI plugin version it was
written for. / A tároló minden kiadása címkézett verzió, és a hozzá tartozó Wooltimate AI plugin-verziót követi.

## v1.3.0 – 2027-01-02

- Follows Wooltimate AI 1.3.0: the new menu of the plugin (where a person finds each switch), things closed by default that the person opens for 30 or 60 minutes with the number on their phone (`closed_area`, `open_areas`), the site's own note (`site-note-update`), and what the "careful" level asks about from now on: every change visitors already see, one yes for several. Works with Wooltimate AI 1.2.4 or newer (the new tools need 1.3.0).

## v1.2.19 – 2027-01-01

- Follows Wooltimate AI 1.2.19: PHP on a live site with the six-digit number of the person's phone (`needs: "phone_code"`), the SEOPress PRO local business fields, FastPixel's cache at plugin updates and pages that redirect. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.18 – 2027-01-01

- Skills only; the plugin stays at 1.2.17. Bricks field notes: new `references/20-woo-v2-pages-from-setup-to-order.md` – building a WooCommerce v2 cart, checkout and multistep checkout from setup to a placed order, what the Woo Setup Wizard really writes and how to undo it, measured on Bricks 2.5.1 and WooCommerce 11.4.2; corrections in files 05 and 10. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.17 – 2026-12-31

- Follows Wooltimate AI 1.2.17, a security update: which steps ask the administrator's password in wp-admin, why a new script is not visible to administrators at first, which calls count as publishing, money or structure, and what is refused in names, forms, imports and undo. Works with Wooltimate AI 1.2.4 or newer; updating the plugin is recommended.

## v1.2.16 – 2026-12-30

- Follows Wooltimate AI 1.2.16: switching a plugin for a limited time on a test site, where a block theme's style comes from, text changes in templates, leftover styles and templates, where a synced pattern is used, settings that point at a missing payment or shipping method. New measured traps of Gutenberg styles and templates, WooCommerce, Elementor, SEO plugins and WordPress. New feedback address: info@simplecreative.hu. Works with Wooltimate AI 1.2.4 or newer (the new tools need 1.2.16).

## v1.2.15 – 2026-12-27

- Follows Wooltimate AI 1.2.15: the new tools in the guides (block changes on several pages, classic content, raw Elementor data, shop checks, closing many orders with a carrier's export), measured traps of Gutenberg, WooCommerce and WordPress (new `references/26-wordpress-code-traps.md`), Bricks 2.5.1 notes. Works with Wooltimate AI 1.2.4 or newer (the new tools need 1.2.15).

## v1.2.14 – 2026-12-25

- Follows Wooltimate AI 1.2.14: PHP runs only after the person's yes (the trial load too), with the tables proposed code may not write; the way through an audit (site or one plugin) with the server's own diagnostics; what an MCP-less helper agent needs from the main chat. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.13 – 2026-12-22

- Follows Wooltimate AI 1.2.13: theme / plugin translations through Loco Translate (`translation-get`, `translation-update`), visible text of an Elementor HTML widget (`elementor-html-replace-text`), Must-Have Cookie banner texts. Works with Wooltimate AI 1.2.4 or newer (the new tools need 1.2.13).
- The first public release with the two site-to-site transfer scripts (`skills/wooltimate/scripts/transfer.sh`, `transfer.ps1`, described under v1.2.12, which was not published separately). `SECURITY.md` and `README.md` say what they do; there is still no other executable file and no telemetry.

## v1.2.12 – 2026-12-21

- Follows Wooltimate AI 1.2.12: site-to-site content package with `scripts/transfer.sh` / `transfer.ps1` (one-time ticket, through your computer), WP-CLI `run`, closing old orders and parcel tracking, many items / term meta / several servers, a firewall seen as "credential rejected", PHP that prints HTML. Works with Wooltimate AI 1.2.4 or newer (the package tools need 1.2.12).

## v1.2.11 – 2026-12-19

- Follows Wooltimate AI 1.2.11: true UTC order dates, the cash-on-delivery payout is not a return, `woo-order-status-set` batches with one yes. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.10 – 2026-12-19

- Follows Wooltimate AI 1.2.10: `woo-order-status-set` (close old orders quietly with real dates) and the parcel fixes (`delivered_at`, `returned`, `stale`). Works with Wooltimate AI 1.2.4 or newer.

## v1.2.9 – 2026-12-18

- Follows Wooltimate AI 1.2.9: `code-file-export` (exact code copy for a move, behind an admin switch), `woo-order-parcels` and parcel tracking in `woo-order-get`. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.8 – 2026-12-18

- Follows Wooltimate AI 1.2.8: `term-update` `full_rebuild` replaces a term description that holds headings (the old markup goes, undoable). Works with Wooltimate AI 1.2.4 or newer.

## v1.2.7 – 2026-12-18

- Follows Wooltimate AI 1.2.7: `text-locate` for text whose storage is unknown; term / comment custom fields through `meta-get` / `meta-update` `object_type`. Works with Wooltimate AI 1.2.4 or newer.

## v1.2.6 – 2026-12-17

- Follows Wooltimate AI 1.2.6: MPN through `woo-mpn-set` / the product tools' `mpn` (never `_mpn` as meta). Works with Wooltimate AI 1.2.4 or newer.

## v1.2.5 – 2026-12-16

- Follows Wooltimate AI 1.2.5: `seo-list` and `seo-audit-missing` `check: "social"` / `fields`, `theme-file-get`, `fields` / `offset` / `per_page` on big Bricks lists, `code-snippet-propose` `run_once` (show the whole code, runs once, no undo), the Bricks skills' calls through the gateways. Works with Wooltimate AI 1.2.4 or newer (with 1.2.4 only what `wooltimate-find` lists).

## v1.2.4 – 2026-12-15

- Follows Wooltimate AI 1.2.4: `approval-plan-create` – for a long task list the deleting / irreversible steps first and ask once; stateless MCP (no session id: `read_only_scope: "connection"` or a read-only connection); `admin_menu` names in the site language; companion-skill version check.

- Version contract (card 255): the skill carries `metadata.version` and `works_with_plugin: ">=1.2.4"`, sends `skill_version` in its first `wooltimate-context` call, tells the person how to update when the plugin says it is too old (`claude plugin update wooltimate@wooltimate-skills --yes`), and with an older plugin uses only what `wooltimate-find` lists. Plugin side: Wooltimate AI 1.2.4, `skill_min` 1.2.4, `skill_latest` 1.2.4.

## v1.2.3 – 2026-12-14

- Follows Wooltimate AI 1.2.3: other plugins' code snippets (`code-snippets-list`, `code-snippet-get`, `code-snippet-status` – switching on shows first, trial + switch after the yes; undo never switches on), `wp-config-constants-get` / `wp-config-constant-set` (admin switch, always a yes), Core Framework colours and scales (`cf-*`), `woo-product-fields-bulk-set` (≤ 100), destroy batches of up to 25 with Bricks ownership chaining, ACF value / group delete, Elementor heading level, `session_id_missing`, `needs_confirmation` in find / describe. References 10, 11, 12, 15, 16, 19, 23 updated with lessons from real projects.

## v1.2.2 – 2026-12-13

- Follows Wooltimate AI 1.2.2: several writes in one `wooltimate-write {"calls": […]}` with one yes (not a transaction; resend with the returned `batch_id`); compact `find` / `context` (`detail: "full"` for the long form; with at most 3 hits `find` brings the schema); publishing rules per level, patterns and coupons; `code-switch-on`; Yoast SEO with the `seo-*` tools and `seo-meta-bulk`; JetEngine building through `rest-write` profiles; shipping tables, `woo-shipping-quote`; ACF options pages for Bricks. References 10, 11, 12, 15, 20–24 updated.

## v1.2.1 – 2026-12-13

- Measured in a real build round (2026-12-12), references 20–25 – measured call sequences, input shapes and traps for JetEngine (Bricks and Gutenberg), Yoast / Rank Math / SEOPress with the `seo-*` tools, shipping plugins and the Google product feed, Fluent Forms and snippet plugins, Bricks add-ons (ACF options page, BricksExtras, Bricks Ultimate add-ons, Core Framework, WP Grid Builder, Advanced Themer) and Gutenberg building with ACF block bindings; each states what the tools cannot do today and what to tell the person.

- Follows Wooltimate AI 1.2.1: `references/12` (the PHP trial is a real run – `side_effects_possible`, `trial_unreachable`, `location: admin`; the code gate flags `$wpdb` structured writes and refuses raw SQL, file-level `use`, `class_alias`, dynamic `constant()`, keyed arrays prepared in a variable), `14` (`comment-update`, `woo-attribute-groups`, `woo-shipping-rates`), `15` (`described-value-set`: high-risk direction, per-field undo), `16` (`uploads-exposure-scan`, `forms-status`, `import-origin`, `wpgb-inventory`, `option-get` candidates), `11` (`rest-write` item routes, the `structure` summary in `wooltimate-changes`), `19` (shared Elementor element = confirmation).

## v1.2.0 – 2026-12-09

- Follows the Wooltimate AI 1.2.0 admin menu (Dashboard · Connections · Rules · Tools · Log · Diagnostics · Skills): the
  local files live under one `wooltimate/` folder (`wooltimate-context` → `local_files`; older `docs/site/` and
  `wooltimate-naplo/` files move once, after a yes), the "Ask Claude" requests of wp-admin (`requests`) are offered and
  closed with `request-done`, and the wp-admin names of the security levels are listed.
- Follows Bricks 2.5 and the 1.2.0 tool changes: `references/09` (2.5 form keys, `inner_content`, `%selector%` and the
  condition rows are now written by the plugin – the "leave to the builder" table became a note for older versions),
  `04` / `05` / `06` (import `warnings[]` and `source_ids`, the filter-index status reader, the template list on a page),
  `07` / `14` (grouped / external products in `woo-product-full`, bulk terms and ACF values), `10` (a destroy call may
  run at once – `executed_without_confirm`; key pages are always confirmed), `12` (no mail / recipient hooks, no
  WooCommerce settings forms in proposed PHP; the correct `function_exists` guard), and three new rows in the symptom table.

## v1.1.7 – 2026-12-09

- Ten new field-note references in the `wooltimate` skill, from the project's test and survey rounds (general, no site
  data; checked against plugin 1.1.5), routed from a new "Field notes" table in `SKILL.md`:
  - `references/10-levels-approvals-refusals.md` – levels, confirmations, live approvals, why a call was refused.
  - `references/11-tool-traps-and-error-codes.md` – using the gateways well; error code table.
  - `references/12-code-and-markup-limits.md` – refused markup, shortcodes, code rights, snippet flow and plugins.
  - `references/13-connect-troubleshooting.md` – HTTPS, lost secret, 401 / 403, firewalls and caches, adapter clashes.
  - `references/14-woocommerce-store-traps.md` – shipping, refunds and e-mails, HPOS, prices, store settings, imports.
  - `references/15-vendor-plugins.md` – ACF / ACPT / JetEngine storage, Fluent, WP All Import, SEO, tracking, cache.
  - `references/16-site-survey-and-diagnostics.md` – survey order, blind spots, local copies, privacy findings.
  - `references/17-performance-probes-and-speedups.md` – measuring, option priming, asset diet, LCP, safe rollout.
  - `references/18-hungarian-eu-webshop.md` – HU store settings, gross / net shipping, legal pages, EAA, filters, CWV.
  - `references/19-elementor-notes.md` – open editor, outline, write traps, Elementor's own MCP, V4, theme ports.
- `bricks-field-notes`: five new references – `15` Bricks 2.4 → 2.5 changes, `16` write traps through Wooltimate AI,
  `17` shop UI patterns, `18` Bricks Ultimate notes, `19` testing and measurement recipes; measured on Bricks 2.5 too.

## v1.1.6 – 2026-12-09

- New skill in the same plugin: `bricks-field-notes` – measured Bricks Builder 2.4 / 2.5 field notes (components, dynamic
  data, loops and filters, styling, Woo v2, templates and popups, forms, developer hooks, performance, vendor traps, working
  through Wooltimate AI, shop grid / cart / checkout, local Docker test sites). Installed together with `wooltimate`.

- New recipe references (measured in test rounds on Bricks 2.5 + WooCommerce; general, no site data), routed from a new
  "Recipes" table in `SKILL.md`:
  - `references/04-bricks-shop-page-set.md` – a whole shop page set, menu and footer in one round; import traps.
  - `references/05-bricks-product-filter-panel.md` – full filter panel; the filter-index wait.
  - `references/06-bricks-one-h1.md` – finding a second h1 (hooked templates), rewriting template conditions.
  - `references/07-product-recipes.md` – variable product in one call, bulk sale with end date, stock states,
    grouped / external products, ACF fields, demo reviews, "discontinued" as a tag.
  - `references/08-bricks-ultimate-check.md` – measuring BU switches; silent BU elements.
  - `references/09-bricks-25-recipes.md` – copy to clipboard, cookie condition, background preload, BU on-sale loop,
    contact form, keys to leave to the builder.

## v1.1.5 – 2026-12-09

- Follows the Wooltimate AI 1.1.5 admin menu: the Skills page is now the Skills tab of Site knowledge
  (`references/03-tapasztalat-naplo.md`, README feedback line).

## v1.1.4 – 2026-12-08

- First public release of the repository: the `wooltimate` companion skill (`skills/wooltimate/SKILL.md` and
  `references/`) packaged as a Claude Code plugin and marketplace (`.claude-plugin/`).
- Add the marketplace with `/plugin marketplace add eliquame/wooltimate-skills`, install with
  `/plugin install wooltimate@wooltimate-skills`.
- `SECURITY.md`: the repository holds Markdown and two JSON descriptors only – no executable scripts, no telemetry.
- `references/03-tapasztalat-naplo.md`: the experience log in the project's `wooltimate-naplo/` folder, only when the
  site's Skills page switched it on (`experience_log: true` in `wooltimate-context`), with a strict never-write list.
- `SKILL.md` "First steps": why Claude Code shows an "Allow" window before each tool and how to end it (the connect
  script's last question or `permissions.allow` in `.claude/settings.json`; `wooltimate-destroy` keeps asking), and
  saving the design notes (`design-notes-get` → `docs/site/design.md`).
- Első nyilvános kiadás: a `wooltimate` kísérő skill plugin- és marketplace-csomagként.
