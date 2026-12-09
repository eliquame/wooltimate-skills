# Changelog

Each release of this repository is a tagged version (`vX.Y.Z`) and follows the Wooltimate AI plugin version it was
written for. / A tároló minden kiadása címkézett verzió, és a hozzá tartozó Wooltimate AI plugin-verziót követi.

## v1.1.6 – 2026-12-09

- New skill in the same plugin: `bricks-field-notes` – measured Bricks Builder 2.4 / 2.5 field notes (components, dynamic
  data, loops and filters, styling, Woo v2, templates and popups, forms, developer hooks, performance, vendor traps, working
  through Wooltimate MCP, shop grid / cart / checkout, local Docker test sites). Installed together with `wooltimate`.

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
