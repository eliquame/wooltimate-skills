# 07 – Form element (measured)

Measured on Bricks 2.4.6 (2026-12). Read `bricks:bricks-forms` first; custom form actions in code: see 08.

## Fields
- Field shape: `{id, type, label, placeholder?, required?}`; types `text`, `email`, `textarea`, `select`, `checkbox`,
  `radio`, … Keep ids short and unique – e-mail templates reference them (`form-field-<id>` is the input name).
- `select` / `checkbox` / `radio` options are **one string with line breaks** (`"A\nB\nC"`), not an array.
  Value:label pairs: `"svc:Service\nquote:Quote"` + `valueLabelOptions:true`.
- Spam protection without code: one field with `isHoneypot:true`.
- Read the form schema with a key filter: the full `fields` repeater schema is ~10 KB.

## No conditional fields
The Form element has no "show field B if field A = X" logic in 2.4.6. Workaround: a small script on the page that
listens to `change` on `[name="form-field-<id>"]` and hides the target field's `.form-group` **and sets it
`disabled`** (a disabled field is not submitted). Verify in a browser.

## Actions are the sensitive part
- Actions (`actions`, `emailTo`, `redirect`, webhooks) send data out. Treat them as owner decisions; AI tooling usually
  refuses to write them. `successMessage` and `submitButtonText` are ordinary text.
- **Saving a form as a user without builder / code rights can drop settings silently** (see 08: Bricks content writes
  without builder capability are discarded; without code rights settings are filtered). Always read the form back.
- With several actions, the message shown is the **last** action's.

## `wp_mail` sender trap
On a site whose host name is not a valid mail domain (typical local dev), `wp_mail()` without a `From:` header fails:
the default WordPress sender built from the host is rejected by PHPMailer validation. WooCommerce and Bricks' own
mails set a sender, so they work. In a custom action always set `From:` and hook `wp_mail_failed` for a readable error.
