# Experience log (`wooltimate-naplo/`) – only when the person asked for it

The site administrator can switch on an experience log on wp-admin → Wooltimate AI → Site knowledge → Skills (off by default).
`wooltimate-context` then answers `"experience_log": true` and `"experience_log_folder": "wooltimate-naplo/"`.
When it says `false` (or the field is missing), write nothing.

## When and where
- At the end of every task, add one short entry to `wooltimate-naplo/YYYY-MM-DD.md` in the project folder you work in
  (today's date; create the folder and the file if needed, append when the file exists). Never write it on the site.
- Tell the person in one sentence that you added the entry and where it is. They read it first and decide
  themselves whether to send it to the address shown on the Skills tab (Site knowledge).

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
