# Levels, approvals and refusals – why a call asks, waits or is refused

When to read: a Wooltimate AI call answers `confirmation_required`, `approval_required` or `refused`, or runs without
asking when you expected a question – and you must tell the person why and who can change it.
Measured on plugin 1.1.5; the site's own answer wins: `wooltimate-context` and the refusal's `hint`. Approvals are
the person's – never look for another way.

## Where the rules are (one `wooltimate-context` call)
| Field | Says |
|---|---|
| `connection_level` | `read` / `draft` / `full` – what the connection may touch at all |
| `security_level`, `security_note` | when it asks (below); `not_chosen` = the older rule of the connection level |
| `role_limits` | what the WordPress role itself may not do (e.g. publish) – no level adds a WP right |
| `code_path`, `code_note` | `chat` / `chat_phone` / `chat_wp_admin` / `wp_admin` / `none` – how code gets in (`12-code-and-markup-limits.md`) |
| `approval_queue`, `mode` | whether some calls wait for an admin in wp-admin; development / staging / production |
| `paused`, `writes_frozen`, `session_mode` | nothing writes now |
| `switched_off` | tools, plugins, code places, uploads, styles, shortcodes an admin switched off |
| `trust`, `trust_note` | an older per-connection switch, still effective only where no level was chosen |

Two layers: the **level** decides *when it asks*; the admin's **rules and switches** decide *what it may do at all*.
A level never loosens the blocklists, masking, the PHP denylist / trial load, PHP in builders, the pause or read-only.

## Security levels (chosen by an admin in wp-admin; never over MCP)
| Kind of call | `super` | `free` | `admin` | `careful` | `read` |
|---|---|---|---|---|---|
| undoable write (a draft, something no visitor sees) | runs | runs | runs | runs | refused |
| undoable write of what visitors already see: text, price, stock, picture, SEO, shared style (from 1.3.0) | runs | runs | runs | chat yes, one for several | refused |
| publishing, bulk write (> 20 items), structure (field group, CPT, global class), trash | runs | runs | runs | chat yes | refused |
| cannot be undone, another plugin's settings | runs | runs | chat yes | wp-admin | refused |
| code: CSS / JS / HTML | runs | runs | runs | chat yes | refused |
| code: PHP (its trial load runs only after the yes; from 1.2.14) | chat yes | chat yes | chat yes | wp-admin | refused |
| money, customer e-mail, customer / order data | chat yes | chat yes | chat yes | wp-admin | refused |

- **PHP on a live site (from 1.2.19):** where the table says "chat yes", the person also types the six-digit number of
  their paired phone; without a paired phone the call waits for wp-admin. No level, full trust or approval plan skips it.
- **From 1.2.17** a call of several kinds gets the strictest answer of them, and these count as follows:
  - *publishing:* a product or variation that goes on sale, however it gets there (status, create, restore, a bridge);
  - *money:* the status of one order as of many; the tax status of a product; a coupon that works again or for more
    people; where the shop sells and ships, coupons on / off, "coming soon"; price cuts of one product that reach 50 %
    together within 24 hours; undoing any of these;
  - *structure:* the address and the page settings of a key page (asks on `careful`);
  - *publishing on `careful`:* a reply to a comment, approving a comment, a visible review.
- **On `careful` from 1.3.0 these count as seen by visitors too:** the texts of any image (a picture used only inside a
  page's text cannot be told from an unused one), an ACF field of a user, an item whose status a plugin made public.
- **Key pages keep what they need (from 1.2.17):** cart, checkout, account and shop page may not lose their block or
  shortcode (`wooltimate_key_page_content`), not even through a synced pattern the page shows. Keep that part, change
  the text around it.
- **Price cuts:** once the person said yes to a price, the next cut is measured from that one; a raise never asks as a cut.
- `super` / `free` / `admin` exist only for a connection whose user has `manage_options` + `unfiltered_html`; on any
  other user they count as `careful`. In wp-admin (Connections → the connection's row) they are called Everything /
  Almost everything / Daily work / Small steps / Read only; quote `security_note`, not this table.
- "runs" means **no preview first**, also on `wooltimate-destroy`: the first call can execute – the answer is
  `status: ok` with `executed_without_confirm: true` and a `note` (the level's name, or that the undo restores
  everything). Read it and tell the person what ran. Want a preview? Send `dry_run: true` yourself; for anything
  visible to visitors, show it before the real call.
- `not_chosen` (older connections): `full` runs undoable writes, asks a chat yes for a call the undo cannot fully
  reverse, and on a production site sends it to wp-admin instead; `draft` writes only drafts / non-public items.

## The three answers
| Answer | Means | Do |
|---|---|---|
| `status: ok` + `change_id` | it ran | check the effect (`verified`), log the change id |
| `confirmation_required` | nothing changed; a preview + `confirm_token` | show the preview, wait for an explicit yes, repeat the **identical** call with the token |
| `approval_required` (`code: approval_pending`) | nothing changed; filed for a site admin; no `change_id` | give the person the approval number (and `approval_url` for the admin); never retry another way |

## confirm_token rules
- Bound to the tool, the exact input (any field), the user, the connection and the target's state at the preview.
  Changed input or a changed item → `token_mismatch`: get a fresh preview, ask again.
- Single token: 10 minutes, once (`token_used`, `token_expired`, `token_malformed` = not copied unchanged).
- **Batch** (`confirm_batch`): send each further preview with `"confirm_batch": "<first token>"`; `batch.covers` lists
  the calls – show the whole list, one yes covers each, repeat each call with the same token. 30 minutes after the last
  use, at most 2 hours and 20 calls; a batch takes no new call once one ran. `token_busy`: repeat in a moment.
- **`needs: "phone_code"` (PHP on a live site, from 1.2.19):** repeat the identical call with `confirm_token` **and**
  `phone_code` = the number the person reads from their authenticator app, at once (it lives half a minute and works
  once). Missing, wrong, late or used → nothing runs and the same token stays valid: ask for the next number. Several PHP
  calls of one `calls` batch: each its own token, one `phone_code` beside `calls` (tell the person how many pieces it lets run; the answer's `phone_covered` counts them). Five wrong numbers in ten minutes close
  it: then only wp-admin. No phone at hand: `"phone_code": "wp-admin"`. Never guess a number, look for it (mail, files,
  the site) or keep it; never ask for the QR code or the key of the pairing.
- Never batched (own token; a batch token there → `token_mismatch`): code / PHP, money, a customer e-mail, a plugin
  switch, a vendor plugin's high or destructive ability. Never add calls the person has not seen.
- Send confirmed calls with an `idempotency_key`; after a lost answer repeat the same call with the same key – see
  `11-tool-traps-and-error-codes.md`.

## Approvals (wp-admin)
- `approval-get {"approval_id": n}`: state (pending, approved, rejected, expired, stale, executed …; for code `state`:
  waiting / rejected / approved_not_running / running). Once approved, repeat the same call with `approval_id` – it runs
  once. Pending requests expire after 3 days.
- `approval_mismatch` = your repeat differs from the approved input; `approval_target_changed` = the item changed since:
  new request. `approval_rejected` / `approval_cancelled` (an admin's) / `approval_expired`: nothing changed – say so.
- **Password steps (from 1.2.17).** In wp-admin some steps ask the administrator for their own WordPress password, namely approving
  code or a wp-config change, switching code writing on, showing a script to administrators, releasing a held e-mail,
  turning the e-mail hold off, a freer level, full trust or a new connection that starts free. Rejecting and switching off
  never ask. Tell the person to expect it. **Never ask for, accept or type that password in the chat.** Someone who logs
  in with Google only must first set a password on their profile page.
- A tool the admin set to "always ask first" waits in wp-admin on a live site on every level (from 1.2.17).
- `object_busy`: another call is writing one of the same items – wait a few seconds and send the same call again.
- An import that was interrupted before the update to 1.2.17 cannot be continued: start it again.
- Terminal use (`wp mcp-adapter serve`) is read only from 1.2.17; the site's owner sets `WOOLTIMATE_MCP_STDIO_LEVEL` to
  `draft` or `full` to write that way.
- SEO fields of Yoast are written by `seo-update` only, not as custom fields.
- `approval-cancel {"approval_id": n}` withdraws **your own** pending request (e.g. before proposing a better version);
  someone else's or a decided one → `approval_not_found` / `approval_not_pending`.
- A `draft` connection's write to a published content item (post, page, product, variation, public term) is
  `level_draft_public` – or waits for approval if the admin switched that on. Settings, options, customers, styles,
  templates, menus and comments stay refused for `draft`; orders and customers are `level_draft_customer` (from 1.2.17).

## Money, customers, e-mails
- Counts as money: a value that raises risk (price cut, free shipping, tax / currency change), customer or order data,
  a call that can e-mail a customer, and any general writer whose effect cannot be seen but may reach shop, payment or
  mailing data (REST writer, a vendor ability without a profile, an order import). Orders, refunds, coupons,
  customers: use Wooltimate AI's own tools (`wooltimate-find`), not a REST writer. **From 1.2.17** the REST writer
  refuses products, product terms, reviews and tax rates too and names the tool to use (`wooltimate_rest_own_tool`);
  only a few product fields without a tool of their own stay open, with a yes. `wc-analytics` is reports only, and a
  module, licence or connection of a plugin is not switched over REST.
- E-mails an agent write would send are **held** for an admin (released or discarded in wp-admin; deleted unsent after
  7 days); you only learn the count. Not held: e-mails of an order status change the person asked for (the preview
  names them), cron and background jobs. If another plugin replaces `wp_mail()`, the preview says the hold is not
  guaranteed – then treat the call as sending. Customer e-mails: preview only unless the person explicitly asks.

## Live-site guards
- **Reviews:** on a live site an AI-written review stays pending; approving it → `wooltimate_ai_review_held`; an admin
  publishes it. Invented reviews on a live shop are a consumer-protection risk.
- **Publishing** (`content-status-set`; products `woo-product-status-set`): as of 1.2.2 the AI agent on a full
  connection publishes pages and posts of any builder and Bricks templates (the admin's publish switch). Several
  previews may share one yes (`confirm_batch`: the first preview's token) – publishing is undoable, not "cannot be
  undone". One yes opens a series of items you created with Wooltimate AI (not copies, not re-authored items; ≤ 20
  publications, 30 minutes after the last, ≤ 2 hours). A site-wide template never joins a batch. As of 1.2.2 the
  agent also creates patterns (full level) and makes coupons active (full; a yes each – money). As of 1.2.2 a
  `wooltimate-write {"calls": [...]}` batch does the joining by itself: one `confirm_token` for every batchable
  preview of the batch; the calls confirmed on their own keep their token in `results[i].confirm_token`. A coupon's
  `code` (and a shipping region's `code`) no longer counts as program code.
  `wooltimate-context` → `role_limits.granted` / `role_limits.raise` say what this connection may do and how to get
  more. Asked every time:
  header, footer, templates with conditions and site-wide default templates. Taking the front page, shop / cart /
  checkout / account page or a site-wide template offline is destructive. A future-dated item → `wooltimate_wrong_status`.
- **Trash and key pages:** trashing (or deleting) the front page, the blog page, the privacy page or the shop / cart /
  checkout / account page is **always confirmed**, on every level and at full trust (`key_page` in the answer, "KEY PAGE"
  in the summary). WordPress resets Settings → Reading when the front or blog page is trashed: undo brings the page
  back, not that setting – tell the person to set it again. With the trash off (`wooltimate_trash_off`) a trash would
  be a permanent delete: a person does it.

## Code rights are not borrowed from a builder
- A Bricks user's "Execute code" permission (or any builder's code right) gives **no** Wooltimate AI code right: PHP,
  JS and builder code follow `code_path` / the code switches (`12-code-and-markup-limits.md`). Read `wooltimate-context`
  before promising code; never route code through a builder element to get around a refusal.

## Change rows that cannot be undone
A write without a snapshot target is logged as `recorded` (`undoable: false`, the hint says "Recorded in the change
log as #n"); `wooltimate-undo` refuses it (`wooltimate_change_recorded_only`). Say before the call that undo will not
cover it; read the state before, so a person can restore it by hand.

## Refusal → who changes what
| Code | Cause | Who / where |
|---|---|---|
| `level_read`, `level_draft_public`, `level_draft_customer`, `level_draft_no_destructive` / `_high` | connection level | admin raises level (Connections) or enables draft approvals |
| `wooltimate_forbidden` (+ `role_limits`) | the WP role lacks a right (e.g. `publish_pages`) | admin changes the role; level does not help |
| `wooltimate_vendor_forbidden` | the vendor plugin's own permission check | admin grants it in that plugin's role settings |
| `tool_disabled_by_admin`, `level_below_tool_minimum`, `admin_requires_confirmation` | per-tool restriction | admin (tool rules); never auto-approved |
| `structure_write_off` | field-group / CPT editing off | admin switch |
| `wooltimate_rest_read_off` / `_rest_write_off` | plugin off for AI reading / writing | `rest-read-request`, or admin switch |
| `code_level`, `code_switch_off`, `script_markup` | code rights / code switches | see `12-code-and-markup-limits.md` |
| `shortcode_added` | shortcodes off | admin may allow (then high risk each time) |
| `session_read_only`, `read_only_site`, `write_freeze`, `paused` | read-only window, wp-config constant, freeze, pause | admin in wp-admin / wp-config; ends by itself if timed |
| `session_id_missing` | narrowing asked, but there is no MCP session: no `Mcp-Session-Id` reached the site, or the client speaks the stateless protocol (`stateless: true`, `protocol` 2026-07-28 – today's Claude Code has no session at all); refused, never silently widened to the connection | offer the two real ways: with the person's yes `"read_only_scope": "connection"` (narrows every chat of the connection until it expires), or a separate "Read only" connection an admin makes in wp-admin; the `wooltimate-context` answer shows `session_id_seen`, `stateless` |
| `foreign_override` | other code overrides Wooltimate AI's safety in memory | **stop**; admin runs the connection check, removes that code |
| `wooltimate_foreign_guard` | another AI tool tried to write past Wooltimate AI | write through Wooltimate AI; its exception list is not a permission |
| `site_moved` | database bound to another address | admin confirms the new address |

A vendor's own refusal code is not lifted by any Wooltimate AI switch: name the affected item; a person does it in that
plugin, or an admin grants that plugin's right.
