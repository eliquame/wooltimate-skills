# Code and markup limits – what the pipeline refuses, and the PHP snippet flow

When to read: a write is refused for markup, a shortcode or code (`script_markup`, `shortcode_added`, `code_*`,
`bricks_*_refused`), or the person wants custom PHP / JS / CSS. **Where** code belongs and how to check it runs:
`wooltimate-describe {"guide": "code-placement"}` – read it first; this file adds only what it lacks. Measured on
plugin 1.1.5 – the refusal's `hint` wins.

## Markup in any text you write
One rule for every writer (content, blocks, block attribute values, custom fields, ACF texts, variation descriptions,
builder texts) and every role. It looks only at **new** parts – markup the stored text already holds may stay.
- **Allowlist of elements:** ordinary post HTML, form controls, picture / video / audio, canvas, dialog. Anything else
  is code (`script_markup`).
- **Always code:** `script`, `style`, `iframe`, `object`, `svg`, `math`, `noscript`, `template`, `textarea`, `title`,
  `xmp`, `plaintext`, `noembed`, `noframes`; `on…=` attributes, `srcdoc`, `data-wp-*` (Interactivity API); CDATA,
  `<?…`, a comment holding `<`, a bogus comment or doctype; a `javascript:` / `vbscript:` / unusual URL scheme
  (`data:` only for raster images); a tag cut in two by a block boundary; blocks nested deeper than 64.
- Why: WordPress' HTML tag processor and a browser can read these differently (or they run script), so the check
  could be fooled. It is not a judgement on the person's intent.
- Instead: an icon or picture → image block / media; a video → embed block with the URL; a link → plain http(s).
- Exception: an administrator's full connection with the admin's "code inside the builder" switch on may write it –
  then as a high-risk call (destroy gateway, the person's yes).
- A stored text that already holds `svg`, `math`, `noscript`, `template` or CDATA cannot be changed in part by your
  connection (`markup_not_keepable`): change its block with block tools, or a person edits it.
- Markup your role's HTML filter would alter is refused unchanged-or-nothing (`markup_filtered`) – `gutenberg` guide.

## Shortcodes
- A bracketed tag counts as a shortcode when WordPress has it registered – now, or on a front-end page view the plugin
  saw. Until such a view was seen (or when the list overflows) **every** `[` + name counts (fail closed). So "[AKCIÓ]"
  may pass on one site and be refused on another: write test marks as "(teszt)".
- Not shortcodes: digits only (`[1]`, `[2024]`), JSON data (`[{"…"}]`), text in a title.
- New or changed shortcodes are refused (`shortcode_added`) unless an admin allowed shortcodes – then each such write
  is high risk. A REST writer never writes one. Unchanged stored shortcodes stay.

## Page builders (details in the builder guides)
- PHP never goes into a builder (code elements with PHP, query editors, `<?`) – it goes through `code-snippet-propose`.
- JS in code elements / JS interactions / page scripts: only an administrator's full connection with the builder
  code switch on. `{echo:fn}` only for a function on the builder's own echo allowlist; `{do_action:}` only for the
  WooCommerce template hooks the builder's presets print (`bricks` guide, chapter on code).
- Form actions, recipients, sender, reply-to, redirect, webhooks: always a person in the builder (the refusal's
  `next_step` / `builder_edit_url` lead there). Vendor abilities that write notification or e-mail recipients are
  blocked on the bridge too.
- Elementor custom CSS and style writes: `elementor` guide, Style and CSS.

## Names and titles (from 1.2.17)
- Product, variation, category and attribute names, SKU, menu labels, draft titles, coupon descriptions, tax rate names:
  no script, embed, link, form or picture markup and no text-direction control characters; `<strong>`, `<em>`, `<br>`,
  `<sup>` stay allowed. What the stored name already holds may stay. Put a link in the description instead.

## Files, forms and links that count as code (from 1.2.17)
- **XML import files** with a DOCTYPE are refused, and a server without the PHP extension xmlreader takes CSV / Excel
  only: ask for the file as CSV.
- **A form that sends to another website** (a pasted newsletter or search form) counts as code. Use the newsletter
  plugin's own block or shortcode, or an administrator's connection with the code right.
- A script inside an import file is brought in only by a person in wp-admin or by a connection with the code right.
- A Bricks Ultimate link to another website asks one yes.
- **Undo brings no script back** when another connection made the change or somebody changed the item since
  (`undo_markup_filtered`, also with `change-undo-force`), unless this connection may write code. Your own last step
  always goes back. A person can do the rest in wp-admin → Changes.
- **Comments, reviews and order notes** are not written through `rest-write` (`/wp/v2/comments`): use `comment-reply`,
  `comment-update`, `comment-moderate`, `comment-trash`, or the review tools.

## Code rights by connection
| Connection | CSS / JS / HTML snippets | PHP snippets | Builder code (JS, HTML) |
|---|---|---|---|
| full, user with `manage_options` + `unfiltered_html` | as the security level says (`10-…`) | chat yes (or per level), on a live site with the number from the phone; `code_path: chat` / `chat_phone` | with the builder code switch |
| full, any other user | wp-admin approval queue | wp-admin approval queue | refused; builder texts are filtered by the role's HTML rules |
| draft / read | refused (`code_level`) | refused | refused |

`code_path: none` = no code at all (below full, or every code place switched off). Without a chosen security level a
live site sends even the administrator's code to wp-admin (`code_path: wp_admin`). `chat_phone` (from 1.2.19): a live site
with a paired phone – PHP takes the person's number. `chat_wp_admin`: a live site without one – PHP waits for wp-admin,
JS / CSS / HTML go as in `chat`; tell the person once that pairing is possible (Connections → Phone for approvals). Check it before
promising anything.

## The PHP snippet flow
1. `code-snippet-propose {"type", "title", "purpose", "code", "target"?, "location"?}`. Title and purpose without
   square brackets. Code ≤ 16 KB.
2. Static check (refused with a line reason, `code_refused`): `eval` / dynamic calls, shell and system calls, network
   and file writes, raw SQL (`$wpdb->query()` and the like), users / roles / capabilities / passwords, hooks that decide
   logins or rights, Wooltimate AI's own hooks and options, core options such as site URL or active plugins, **e-mail**
   (hooks or options with `mail` / `recipient` in the name – `wp_mail`, `phpmailer_init`, `woocommerce_email_*` – and
   `wp_mail()` / `mail()` / PHPMailer calls) and WooCommerce's own settings forms (`woocommerce_<id>_settings` for e-mail
   classes and payment methods, `woocommerce_bacs_accounts`). A hook name must be plain text (no variable, constant,
   joined text), one hook per call. Rewrite the construct; never try to slip past the check; recipients, senders and
   bank details are set by a person in WooCommerce → Settings → Emails / Payments.
   **Limits that surprise (1.2.1):** a structured `$wpdb->insert/update/replace/delete` is not refused but flagged
   (first line of the preview and of the chat text) – tell the person before you ask for the yes; raw SQL stays
   refused. **From 1.2.14** such a write is refused for the `users`, `usermeta`, `options`, `sitemeta`, `snippets` tables (any
   prefix, `$wpdb->users` too) and for Wooltimate AI's own tables – use `update_option()` or the settings / user tools –,
   for a table the check cannot read (write it in the call: `$wpdb->prefix . 'my_table'`, `$wpdb->prefix . self::TABLE` with
   the `const` in the same class, or one variable set once in the same function; not `$this->table`) and for `$wpdb` handed on (`$db = $wpdb`, an argument, a return, a `$wpdb` parameter): write
   `global $wpdb;` in the function that uses it. File reads need a path written in the call (`__DIR__`, `ABSPATH`,
   `WP_CONTENT_DIR`, `get_stylesheet_directory()` + plain text); `wp-config.php`, dot files, `..` and a path in a
   variable are refused, and so is `wp_upload_bits()`. A request to an address put together at run time and a DOMDocument
   load pass, but lead the preview as a warning: say where it goes and what it sends.
   Also refused: `class_alias`, a dynamic `constant()`, the `DB_*` / key / salt constants, file-level `use`
   (import / alias / trait), the `namespace\` prefix, `dbDelta` / `maybe_*` table helpers, `$wpdb->__get` and other
   `wpdb::` methods, callback arrays in `*_args` / `rest_endpoints` filters. SQL-filter hooks are flagged. Write the
   options array of `register_*` / `register_rest_route` / `->register()` **in place inside the call** – a keyed array
   prepared in a variable is refused. Rule source (read only): `wooltimate-mcp/src/Code/CodeGate.php`.
   **From 1.2.17** the check also refuses reflection and callbacks it cannot read, and a mixed `?> … <?php` block; what it
   cannot judge leads the preview as one warning – read it out. The check is a safety net, the person's yes decides. Code
   that already runs keeps running, but an older snippet that meets a new rule cannot be switched on again as it is:
   propose a corrected version.
3. **The person's yes comes first (from 1.2.14, every level and trust):** `confirmation_required` → show the **whole**
   code and say it has not run yet → after their yes repeat the identical call with `confirm_token`. No dry run, preview
   or batch runs the code. With `DISALLOW_FILE_MODS` in wp-config PHP is refused for snippet plugins too
   (`code_disallowed`); JS / CSS / HTML stay possible there.
   **On a live site (from 1.2.19)** the yes is the six-digit number from the person's phone: `needs: "phone_code"` → after
   the code was shown, ask for the number and send it as `phone_code` beside `confirm_token`
   (`10-levels-approvals-refusals.md`). The same holds for every way PHP runs: a changed version, `run_once`,
   `code-switch-on`, `code-snippet-status`, an undo that brings earlier PHP back, a Bricks code element, the command line
   (`--phone-code`).
4. **Trial load, after the yes:** the site loads the code once in a separate request. The top level really runs – put the work inside
   hooks; prefix names and wrap **each function** in `if ( ! function_exists( 'x' ) ) { function x() {…} }` (a
   `function_exists` + `return` at the file top does not guard: PHP declares top-level functions at compile time →
   "Cannot redeclare" on the second load).
   Passed → written **and switched on** in the same step, `change_id`, undo removes it. Failed (`code_trial_failed`) →
   nothing is written and the yes is used up: corrected code needs a new yes.
   **The trial is a real run.** The answer after the yes carries `side_effects_possible` (+ `side_effects_note`), also
   when the trial failed: code that writes data at the top level (an option, a table, a post, a request) has done it
   once – tell the person when you ask for the yes, and keep the work inside hooks. `location: admin` → only the
   wp-admin test runs.
   `trial_unreachable` is not a fault of the code: the front-end test page answered without reporting back (a page
   cache or a CDN). Nothing is written. If the wp-admin test passed, call again **without** a token (a new
   `idempotency_key`): the preview now carries the warning – relay it in plain words and only after a **new** yes repeat
   with `confirm_token`; then the code is switched on (over an AI connection the wp-admin test only checks that the code
   loads; admin hooks did not run). If it failed too, the person can paste the code by hand.
   wp-admin path: the call only files a proposal (`approval_required`); the admin's approval runs the same check,
   trial load and switch-on; a failed trial writes nothing and the row says why. Follow it with `approval-get` (its
   `state`: waiting / rejected / approved_not_running / running).
5. Verify the effect (`code-placement#verify`).

## Changing code you already placed
- Send a **new version**, never a second copy: `code-snippet-propose` with `snippet_id` = the ref from the first answer
  or `wooltimate-changes` (`"wpcode:12"`, `"code-snippets:5"`, `"file:code-…"`). The trial runs without the earlier
  version, so the same function name does not hit "cannot redeclare"; the earlier version is switched off only after a
  successful trial and is kept – undo of the new one switches it back on (PHP: that undo asks a yes, because the earlier
  version is trial-loaded once). If the earlier one cannot come back, the undo changes nothing and says why;
  `"remove_only": true` (1.2.14) only removes the new version, the earlier one stays off. Same place and type; give `location` again.
- A second copy beside the first declares the same functions → fatal error on the trial (or the site). Do not stack
  copies when "it does not work" – find why with `diag-hooks` / `diag-error-log`.
- A pending proposal you want to replace: withdraw it first (`approval-cancel`), then propose the new version.
- Only code Wooltimate AI wrote can be switched or removed through it (`code_not_ours` otherwise).
- Code of ours that is **switched off** (list of running code, its crash fuse, or replaced): `code-switch-on {"ref": "…"}`
  (from 1.2.2) – the switch and the code check run again; PHP asks the person's yes on every security level
  (`wooltimate-destroy`, show the code), then a fresh trial load, and only a passed one switches it on; on the "careful" level it is refused
  (`code_level`) – an administrator switches it on in wp-admin → Permissions → Running code. JS / CSS at once; undo
  switches it off again.
- **A script is hidden from logged-in administrators first (from 1.2.17):** JS, or HTML with a script in it, that comes
  from the chat reaches visitors and customers at once, but not an administrator until they press "Show it to
  administrators too" (wp-admin → Permissions → Running code). So "I do not see it" from the person usually means
  this, not a fault: ask them to press the button or to look in a private window. Where the condition cannot be set
  (Code Snippets, a Bricks code element, a multisite network) the script asks one yes instead. CSS and plain HTML:
  unchanged.
- **Any** snippet of Fluent Snippets / WPCode / Code Snippets, also one a person pasted (from 1.2.3; an administrator's
  full connection, the place's code switch on): list them all with `code-snippets-list` (paged, no code; `"query"`
  finds a hook / function in every snippet's code – short masked lines with line numbers); read one with
  `code-snippet-get {"ref": "fluent-snippets:<file>.php"}`
  (a window of lines, secrets masked); switch it **off** with `code-snippet-status {"ref": "…", "active": false}`
  (your own code at once; from 1.2.17 a snippet a person made asks one yes first, and undo does not bring it back –
  say so); **on** with `"active": true`
  (`wooltimate-destroy`: the first call only shows the code and the check, then always the person's yes – show the code and say that "yes" means a
  one-time trial run, then the switch-on if it passes; a failed trial keeps it off and uses the yes up). Never
  through `rest-write` (the vendors' REST routes stay closed). Not from here: Code Snippets "run once" snippets,
  Fluent's mixed PHP + HTML kind, code the check refuses – the person uses the plugin's own screen.
- The trial answer says what really ran (`trial_ran_as`: page and user; `hooks_not_run`): code on `admin_init` /
  a custom hook did **not** run in a front-end or login-less wp-admin trial – its effect was neither tested nor done.
  Code on `init` **does** run in the trial, on the live site: keep an `init` snippet free of writes (options, posts, mail)
  until the trial is past.

## Code switches (admin, wp-admin)
- Four places: snippet plugin, child theme, mu-plugin, builder code. Measured on 1.1.5: on by default without an end;
  an admin can switch a place off or give it 1 / 7 / 30 days. An expired switch stops **new** proposals only;
  code already approved keeps running – unless an admin switched the place off, which stops that place's files.
- `code_switch_off` = this place is off now: nothing was written. `code_target_unavailable` = that snippet plugin is
  not active → `target: "auto"`. With code off, hand the code over as text with where it should go.

## Snippet-plugin traps
- **WPCode:** it runs snippets from its own cache. A snippet only set to draft can still run until that cache is
  rebuilt; Wooltimate AI rebuilds it when it switches one off. If you see a "switched off" WPCode snippet still acting,
  report it – do not add a counter-snippet.
- **Fluent Snippets:** snippets are files; in its standalone mode they can run even while the plugin is switched off,
  and their state cannot be read then. Never say "it no longer runs" without checking the effect. It also executes the
  code when saving – which happens only after the yes and a passed trial load.
- **Code Snippets:** its safe mode is a wp-config constant – a person's step.
- After removing code, read back that it is gone (`code_snippet_left` names a leftover).
- Snippet plugins that publish their own write abilities to every MCP client (the adapter's default server) bypass
  this flow: write code only through Wooltimate AI.

## PHP that prints HTML
- In a snippet, print HTML with `printf` / `echo` and `wp_kses_post()` instead of closing and reopening PHP
  (`?> … <?php`): the checks read such a block as raw output and may refuse it.
