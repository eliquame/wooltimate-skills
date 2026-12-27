# Bricks 2.5 recipes through Wooltimate AI (and keys to leave to the builder)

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
required, `value` only with `==` / `!=`. Conditions are a destroy-gateway write (guide `bricks#write`). `inner_content`
is writable on 2.5 too.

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
- Through the MCP: the form's look, texts and `fields` (`id`, `type`, `label`, `required`, `width`; 2.5 field keys
  `description`, `time24hr`, `noCalendar`, `l10n`; form `autofocusField`, `description*` styles).
- **Not** through the MCP (by design): actions, recipients, sender, redirect, captcha. The refusal's `next_step` and
  `builder_edit_url` lead to the builder (form element → Actions): tell the person what to set; do not look for another
  way.

## Bricks 2.5.1
- Template condition rows have an `id` that the writer takes: send back what you read, so each row stays the same row in
  the builder (measured on 2.5.1; plugin 1.2.14+).
- From Bricks' own skills 0.2.1, **not measured here**: component repeater properties take `icon` fields (send the icon
  object as stored); spacing has logical keys (`_marginInlineStart`, `_paddingBlockEnd`, `_insetInlineStart` …) next to
  the physical ones. Read the key back and look at the page before you rely on it.

## Older plugin versions
A plugin older than 1.2.0 refuses the 2.5 form keys above as if outgoing (`bricks_outgoing_refused`) and the element
condition `inner_content` as "not registered" (`bricks_condition_refused`), and leaves `%selector%` in element custom CSS
as it is: set those in the builder, write `%root%` in CSS. From 1.2.0 on they are written / replaced (`input_notes`).
A condition the builder shows but the list lacks: set it in the element's Conditions.
