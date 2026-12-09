# Bricks 2.5 recipes through Wooltimate (and keys to leave to the builder)

**When:** the site runs Bricks 2.5 and you need one of the newer features, a contact form, or a BU loop. A plugin guide
that says "Checked with Bricks … up to 2.4.x" is still the base (`bricks`); these shapes were measured on 2.5.

## Copy to clipboard (button)
`bricks/update-element-interactions` on the button (the dedicated tool validates; interactions nested in
`add-element` are not checked):
```json
[{"trigger": "click", "action": "copyToClipboard", "copySource": "element", "copySelector": "#brxe-<target id>"},
 {"trigger": "copySuccess", "action": "startAnimation", "target": "custom", "targetSelector": "#brxe-<target id>",
  "animationType": "shakeX", "animationRepeat": 3},
 {"trigger": "copyFail", "action": "setText", "target": "self", "actionText": "Copy: %copyText%"}]
```
The target needs a real `#brxe-` id in the HTML (own style or `_cssId`, see guide `bricks#elements`).

## Cookie condition
`{"key": "cookie", "cookie_name": "<name>", "compare": "exists" | "not_exists" | "==" | "!="}` – `cookie_name` is
required, `value` only with `==` / `!=`. Conditions are a destroy-gateway write (guide `bricks#write`).

## Background image preload (LCP)
`_background: {"image": {…}, "preload": true}` → `<link rel="preload" as="image" fetchpriority="high">` in the head and
no lazy class on the element. Use it only on the first-screen hero. It does not act on a dynamic image inside a loop.

## Product card with type-dependent button
Two `product-add-to-cart` elements with opposite conditions (`woo_product_type` `==` `simple` / `variable`), a sale
badge `text-basic` with `woo_product_sale` `==` `1`, `product-title {"tag": "h3"}`. Base pattern: guide
`bricks#woocommerce`.

## BU on-sale loop (BU `ultimate_query` module on)
1. `bricks/add-element` block `{"hasLoop": true, "query": {"objectType": "wooQuery"}}` with its card children.
2. `wooltimate/bricks-outline {"id", "element"}` → `document_hash`.
3. `wooltimate/bu-element-set {"id", "document_hash", "element", "settings": {"wooQueryTpes": "onsale",
   "productsNumber": 4}}` (the key's spelling is BU's own).
Verify on the published page or with `{post_title}` in a native text inside the loop – the preview leaves BU out.

## Contact form
- Through the MCP: the form's look, texts and `fields` (`id`, `type`, `label`, `required`, `width`).
- **Not** through the MCP (by design): actions, recipients, sender, redirect, captcha. Tell the person it is one step in
  the builder (form element → Actions) and what to set; do not look for another way.

## Leave to the builder (refused or not applied through the MCP today)
| Key | What happens | Do |
|---|---|---|
| Form 2.5 display keys `description`, `noCalendar`, `time24hr`, form `autofocusField` | refused as if outgoing (`bricks_outgoing_refused`) by plugin versions that do not know them yet | ask the person to set them in the builder |
| element condition `inner_content` | `bricks_condition_refused` ("not registered") – Bricks registers it only inside the builder | builder |
| `%selector%` in element custom CSS | not replaced | `%root%` or the real `#brxe-<id>` |
