# Changelog

Each release of this repository is a tagged version (`vX.Y.Z`) and follows the Wooltimate AI plugin version it was
written for. / A tároló minden kiadása címkézett verzió, és a hozzá tartozó Wooltimate AI plugin-verziót követi.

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
