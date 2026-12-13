# Experience log (`wooltimate/kozossegi-naplo/`) – only when the person asked for it

The site administrator can switch on the experience log in wp-admin → Wooltimate AI → Dashboard ("Community
collaboration" card) or Skills → Companion skill – the same switch, off by default. `wooltimate-context` then answers
`"experience_log": true`; the path is `local_files.files.community` (`wooltimate/kozossegi-naplo/YYYY-MM-DD.md`).
`experience_log_folder` (`wooltimate-naplo/`) is only the older place. When `experience_log` is `false` (or missing),
write nothing.

## When and where
- At the end of every task, add one short entry to `wooltimate/kozossegi-naplo/YYYY-MM-DD.md` in the project folder
  you work in (today's date; create the folder – and `wooltimate/README.md` the first time – and the file if needed,
  append when the file exists). Never write it on the site.
- Entries at the older place (`wooltimate-naplo/`): tell the person once and, after their yes, move the files to the
  new folder.
- Tell the person in one sentence that you added the entry and where it is. They read it first and decide
  themselves whether to send it to the address shown on the Dashboard's "Community collaboration" card ("Send the
  Wooltimate AI experience log." asks you to prepare it).

## What one entry holds (in the person's language; at most ~10 lines)
```
## HH:MM – <the task in one sentence>
- Tools used: <number> (writes: <number>)
- Walls: <status + code + the first sentence of the hint>, e.g. "refused · shortcode_added · …" (or "none")
- How it was solved: <one or two sentences>
- Suggestion: <what would have made it easier – for the plugin, a guide or this skill> (or "none")
```
Optional: the site's own friction rows of the task, summarised with the read tool `friction-list`
(`wooltimate-read {"tool": "friction-list", ...}`) – counts and codes only.

## Never write into it
- secrets of any kind: passwords, connection codes, API keys, tokens, cookies, nonces, `confirm_token` values;
- personal data: names, e-mail or postal addresses, phone numbers, IP addresses, user logins;
- customers, orders, refunds, coupons or payment details;
- URLs that carry a token, a key or a signature (write only the path without its query, or nothing);
- page, post, product or e-mail text word for word (describe it instead: "the About page's second section");
- the content of the design notes or the site guide.
When unsure whether something belongs to the list above, leave it out.
