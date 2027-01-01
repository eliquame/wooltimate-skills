# Tool traps and error codes – using the gateways well

When to read: `wooltimate-find` does not bring the tool you expect, a call fails on its input, an `ok` answer did not
change what you wanted, or an error code is not in the guides. Working order, `dry_run`, `expected_hash`, batched reads
and thrifty reading are in the `start` guide (`#order`, `#thrifty`) – not repeated here. Measured on plugin 1.1.x.

## Finding the tool
- `find` ranks by keywords and synonyms. **English keywords work best**; Hungarian everyday phrasing ranked the right
  tool low in measurements (a "best sellers" question put `top-sellers` 6th). Try two or three phrasings before
  concluding a tool is missing: `"price update"`, `"get elements"`, `"terms set"`.
- Measured misses: one product's price → `woo-price-bulk-update` (the name says bulk, one item works); "assign terms
  to post" → `content-terms-set` (found via "content update").
- `partial: true` = no tool matched every keyword. An empty result does not mean the site lacks the data.
- `available: false` + reason in a `find` row: an admin switched that tool, plugin or place off. Do not hunt for a
  substitute – tell the person what is off (`wooltimate-context` → `switched_off`).
- `find` accepts `query`, `keywords` (text or list) and `search`; `describe` warns about unknown names and suggests
  the nearest ones.

## Before a write: describe, then match the names exactly
- Run `wooltimate-describe` for every tool you have not used in this session. Key names differ between tools of the
  same family (`id` / `postId` / `classId` / `elementName`; a finder that wants `name`, not `query`); some tools take
  aliases, most do not. A refused first call names the right key – read it, do not guess again. As of 1.2.2 `id` /
  `object` / `post_id` are read as the tool's own name for its object (`input_notes` says so), a reader's `type`
  (post / term) defaults to `post`, an error on the input brings `input_schema` + `example`, and `find` with at most
  3 hits already carries the schema (no describe needed then).
- `intent` goes at the top level next to `input` (inside `input` it is refused). One sentence; also say it in chat.
- A vendor tool's own `dryRun` flag runs as the gateway preview (`dry_run_note` in the answer: nothing was written).
- For some bridged vendor writers the preview only echoes the input; validation happens on the real call. Read the
  real call's answer as carefully as the preview.
- Under a chosen security level the destroy gateway may execute on the first call (see `10-levels-approvals-refusals.md`).

## Retries: `idempotency_key`
- Same key + same input after a lost answer (broken connection): `replayed: true`, the same `change_id`, it ran once.
- `idempotency_in_progress` = the first call is still running: ask again later with the same key and input.
- `idempotency_conflict` = the key was used for a different call: new key for a new call.
- `ECONNRESET` / a timeout on a confirmed call: repeat the **same** call with the **same** `confirm_token` and the same
  `idempotency_key` (it ran once, or runs now). A `confirm_token` lapses (`token_expired`): ask for a new preview, show it
  again, wait for a new yes.
- A confirmed call repeated **without** its key after a lost answer meets an already-used token: check
  `wooltimate-changes` before anything else – it probably ran.

## "ok" but nothing (or something else) happened
| Sign | Meaning | Do |
|---|---|---|
| `approval_required`, no `change_id` | waiting for an admin; nothing changed | say so; never "done" |
| dry_run `no_change: true`, "Nothing would change" | the call would do nothing (e.g. a percent change on an empty sale price) | fix the input; do not run it |
| `verified: false` + `mismatches[].reason` | the site dropped or rewrote a value | tell the person; check the stored value |
| `human_summary` count looks off | it is a summary | trust the preview's before → after list |
| code "written" | the file exists, not that it runs | `code-placement` guide `#verify` |
| vendor writer says success | some vendor writers accept an unknown key and store nothing | read the field back by its real key |

`verified: false` is a **false alarm** when a builder only normalises what you sent (spacing, key order, booleans):
the object's own hash / read-back shows the intended value. It is **real** when the read-back differs in meaning.
Never report success the answer does not show; undo first if the visible result is wrong.

## Reading cheaply
- Narrow first: one element, one chapter, `per_page` small, a finder instead of a full list, `content-get` with
  `content_format: "text"` and `offset` / `length` for long pages.
- `wooltimate-read {"calls": [...]}` takes 1–10 read calls (more → `invalid_input`); writes are never batched this way.
- Measured costs (plugin 1.1.3, a copy of a real shop): `diag-snapshot` ≈ 3–4k tokens, `design-profile` summary
  ≈ 3k; a builder's own ability list through a vendor MCP ≈ 73k characters unpaged, a product page read through it
  ≈ 3 × 72k – Wooltimate AI's readers are paged and filtered. A tag finder in one call (≈ 1.6 KB) replaced 15 paged
  list calls (≈ 40 KB). A whole simple task (read a page, add 5 elements, change price + stock) cost 36–50k net
  tokens in 3–12 calls; complex loop + component work 22–29 calls.
- `friction-list` (read) summarises this site's refusals and errors by code – useful before a long task on a site you
  already worked on.

## Error codes
| Code | Meaning | Do |
|---|---|---|
| `unknown_tool` (+ `did_you_mean`) | no tool of that name here (also a tool that never exists, e.g. a PHP runner) | take a suggested name or `find`; never reach for another MCP server |
| `wrong_gateway` (+ `gateway`) | the tool's risk class runs on another gateway | repeat the same input on the named gateway |
| `vendor_version_refused` | the plugin version behind the tool has a known hole | the person updates the plugin |
| `tool_unavailable` | not registered now (plugin off, module off) | `wooltimate-context`, tell the person |
| `tool_crashed` | unexpected failure, nothing changed | retry once; then report with the time |
| `invalid_input` | input does not fit the schema | `describe`, fix the named key |
| `batch_stopped` (1.2.2) | a call of a `wooltimate-write {"calls"}` batch failed; the ones before it ran | fix that call (`results[i]`), send the batch again with the answer's `batch_id` – what ran comes back `replayed` (without it: a new batch, runs again) |
| `unknown_guide` / `unknown_guide_chapter` | that guide / chapter is not offered here | use the listed ones |
| `token_mismatch`, `token_used`, `token_expired`, `token_malformed`, `token_busy` | confirm token problem | `10-levels-approvals-refusals.md` |
| `phone_code_missing`, `phone_code_malformed`, `phone_code_wrong`, `phone_code_used` (1.2.19) | PHP on a live site: the number from the person's phone is missing or does not fit; nothing ran, the token is still valid | ask the person for the number the app shows now, repeat the identical call with the same `confirm_token` |
| `phone_code_locked`, `phone_code_none`, `phone_code_broken` (1.2.19) | too many wrong numbers / no paired phone / the site's keys changed | repeat without `confirm_token` and `phone_code`: it waits for wp-admin; tell the person |
| `approval_*` | approval state | `10-levels-approvals-refusals.md` |
| `hash_mismatch` / `expected_hash` mismatch | the item changed since you read it | read again (the hint names the right reader), show the difference |
| `write_conflict` | the item changed while the call was checked | read again; a confirmed / approved call needs a new preview |
| `object_busy`, `locked`, `editor_unsaved` | another call or an open editor holds it | wait; builder locks: the builder guide |
| `object_write_limit` | too many writes to one item per minute | you are looping – stop, check `wooltimate-changes` |
| `wooltimate_no_change` | the values sent are the stored ones | nothing to do (in a batch: an `unchanged` row, the rest runs) |
| `wooltimate_nothing_to_change` | the call names nothing to change (a missing field) | send the field the message names |
| `masked_value_in_input` | you sent back a masked `[rejtve]` value | leave the field out or ask for the real value |
| `mojibake_in_input` | double-encoded UTF-8 | resend clean UTF-8 |
| `content_loss` | the new text drops most of the stored text / media / blocks | send it complete or use block tools |
| `builder_managed` | a page-builder page; content writes refused | builder tools; title, excerpt, SEO stay writable |
| `undo_conflict`, `wooltimate_change_recorded_only` | later edit on the item / a recorded-only row | `start#undo`; `10-levels-approvals-refusals.md` |
| `script_markup`, `shortcode_added`, `code_*` | code or shortcode in the input | `12-code-and-markup-limits.md` |
| `level_*`, `wooltimate_forbidden`, `*_off`, `paused`, `foreign_override` | rights and switches | `10-levels-approvals-refusals.md` |
| `not_authenticated`, HTTP 401 / 403 / 503 | connection problem | `13-connect-troubleshooting.md` |

Any other code: read `hint` and follow it; on `refused` do not try a second route to the same effect.

## Batches, bulk tools and Bricks calls (1.2.3)
- `wooltimate-destroy {"calls":[…]}`: up to 25 calls under one yes; `wooltimate-write {"calls":[…]}`: up to 10. Several
  Bricks writes on one page: the batch chains the Bricks envelopes (`expectedOwnership`, `resourceDigest`) – send the
  first call's, not one read earlier. Per object about 20 changes a minute (`object_write_limit`): a long loop on one
  page is a sign to batch, not to retry.
- The **same change on many items** (one field on 80 products) is a bulk tool, not a batch: `woo-product-fields-bulk-set`
  (≤ 100 products, one yes; `describe` for the fields). Catalogue repairs of different kinds: one `calls` batch.
- The `bricks/…` names of the official Bricks skills run here as `{"tool":"bricks/…","input":{…}}` on the gateways
  (`bricks` guide, start).
- `bricks/commit-agent-file` asks for the whole page (~60k tokens): read with `bricks/resolve-agent-file` and write with
  the element-level writers. `bricks/list-color-palettes` is too large: read one palette. `set-design-setting` with an
  empty value may answer a read-back mismatch although the write happened – read the setting, do not retry.
- Global classes, variables and palettes share **one version**: one writer at a time, re-read right before each write.

## 1.2.1 notes
- **`rest-write` on an item route** (`/wp/v2/posts/<id>`): the id lives only in the path – an `id` in `params` is
  refused. A key page (shop, cart, checkout, home…) asks for a yes on a DELETE, on any status but `publish`, and on a
  `date` / `date_gmt` change (a future date takes the page offline). The call cannot be undone – prefer `content-*`
  tools, which can.
- **`wooltimate-changes` `structure`:** a builder change (Bricks, Elementor) carries a short summary of the page's
  elements: counts before / after and the ids added, removed and moved (long lists end in `*_more` counts). Use it to
  check that a write touched only what you meant, before saying "done".

## Many items at once, term meta (1.2.12)
- A list of many items: use the list tool (`seo-list`, `code-snippets-list`, `woo-emails-list`, `content-list` with
  `fields`) – never a loop of `*-get` calls.
- Term meta (e.g. a Hitek / WooCommerce second category description `seconddesc`): `meta-get` / `meta-update` with
  `object_type: "term"`. A whole category description with headings: `term-update` with `full_rebuild` – the answer
  names the replaced headings (`markup_removed`); check them.
- Several MCP servers on one machine (one per site): batch the writes (`calls`, a bulk tool, an approval plan) so the
  person answers few prompts.
