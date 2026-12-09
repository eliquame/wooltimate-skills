# 05 – WooCommerce v2 elements (measured)

Measured on Bricks 2.4.6 + WooCommerce 11.3.1 (2026-12): Cart v2, Checkout v2 (single and multistep), Account v2,
Dynamic Fragment, full purchase with a mail catcher. Read `bricks:bricks-woocommerce` first.

## Prerequisites
- Cart v2, Checkout v2, Account v2, Dynamic Fragment and the ~52 modular `woocommerce-*` elements exist only when the
  setting `woocommerceUseAdvancedModularElements` is on. When off, the element names are simply unknown
  (`invalid param`), and the error does not point at the setting.
- They work only on the WooCommerce cart / checkout / my-account page or a template assigned to it.
- The Setup Wizard abilities (Woo setup read / plan) need `manage_options`. The preset trees are the JSON the wizard
  produces (`includes/woocommerce/presets/`).
- Woo templates (`wc_cart`, `wc_form_checkout`, `wc_account_*` …) are applied by **type + published**, not by
  conditions.

## Writing a preset tree as a non-admin (checklist; saves whole rounds)
1. **`{do_action:…}` tags** need code rights. If you must remove them, know what is lost: on the thank-you state the
   bank-transfer details (still in the e-mail), the terms checkbox hook, order attribution, and extra hooks of login /
   register forms (captcha, privacy text).
2. Raw `<a href="{woo_url:…}">` inside text settings may be refused by code filters; use a `text-link` element.
3. **Drop keys that are not registered controls** – Bricks' own presets contain some, and Bricks' own ability
   validation rejects them: `_rowGap` on Woo form wrappers (e.g. `woocommerce-checkout-order-summary`),
   `commonFieldStylesRequiredMarkerColor`. Removing them changed nothing visible. Compare every element's settings with
   its schema before sending.
4. **Rewrite conditions without `<` / `>`** (they are destroyed for non-admin savers, see 06). 9 v2 presets are
   affected: full-cart branch, free-shipping bar, mini cart, checkout and order summary, account orders / view order /
   downloads.

   | Preset intent | Write instead |
   |---|---|
   | `{woo_cart_items_count} > 0` | `!= 0` |
   | `count < 1` (empty) | `== 0` |
   | "has value" | `empty_not` |
   | `progress < 100` | `!= 100` |
5. Send big trees in pieces: the frame first, then each child with `parentId`. A ~26 KB single call failed on the
   client; 7 calls of 0.9–7.5 KB passed and are undoable one by one.
6. Write conditions in a separate small batch after the tree; condition ids must be unique per element.

## Multistep checkout
- Generate with the predefined-element provider, not the wizard key:
  `Woocommerce_Predefined_Elements::generate('generate', 'complete-checkout-block', [], [ 'generator_page' => 'checkout',
  'generator_area' => 'state-checkout', 'checkout_fields' => WC()->checkout()->get_checkout_fields(), 'multistep' => true ])`.
  The wizard's `v2-multistep` key alone **silently returns the single-step tree**.
- Result: step nav (`woocommerce-checkout-step-nav-item` per step), 6 `woocommerce-checkout-step` (`stepId`:
  account-login, customer-info, shipping, extras, order-review, payment), Back / Next as plain `button` elements with
  an interaction `{action:"checkoutStep", checkoutStepMode:"next"|"prev"}`, and ~20 `{do_action}` text elements.
- Conditional steps: login only with `woo_checkout_login_step_needed == 1`; shipping only with
  `woo_checkout_needs_shipping == 1`.

| Step option | Measured behaviour |
|---|---|
| `allowDirectEntry` | nav can jump straight to that step; earlier steps unlock |
| `validateBeforeLeave` | off by default (empty fields pass until "Place order"). On: blocks, sets `aria-invalid`, focuses the first invalid field, but shows **no message text**, no `aria-describedby`, no live region – add your own notice |
| `autoFocusFirstField` | only on page load, **not** on Next / nav (control text says "when the step becomes active") |

- Unreached nav items are `aria-disabled`; completed ones can be revisited; no URL hash.
- Step changes fire `bricks/woocommerce/checkout-step-changed` on `document.body`.

## Events: listen on `document.body`
`bricks/woocommerce/fragments/refreshed`, `…/cart-contents-changed` and `…/checkout-step-changed` are dispatched on
`document.body` **without `bubbles`**. A listener on `document` never fires. The Academy gives only the names.

## Dynamic Fragment
- Re-renders on WooCommerce cart events (`added_to_cart`, `removed_from_cart`, `updated_wc_div`,
  `updated_cart_totals`, `wc_fragments_refreshed` …) via `?wc-ajax=bricks_get_woo_dynamic_fragments`; cached HTML is
  reconciled by cart hash.
- The target is signed (`wp_hash`); password-protected or non-public sources are refused.
- Does **not** work inside a component instance or a query loop. Allowed areas: header, content, footer.

## Free orders and the payment section
- A block with class `brx-woo-payment-section` around `woocommerce-payment-options` is hidden by pure CSS
  (`:has([data-brx-needs-payment=false])`) when no payment is needed. Keep the class when restyling.
- A 100 % coupon alone does not zero the total (shipping remains): add free shipping to the coupon and set the free
  shipping method requirement to "coupon" or "either".
- Thank-you preset: the "Payment method" row shows empty for free orders – condition it on
  `{woo_order_payment_title}` `empty_not`. The heading also shows for **failed** orders – add
  `woo_order_has_status != failed`.

## Cart coupon `ajaxUpdate`
On in the v2 preset: `wc-ajax=apply_coupon` + cart HTML refresh, no reload (~1.5 s locally). Off: form POST with a full
reload (~2.4 s). Same result – keep it on.

## Form field traps (accessibility, HTML validity)
- `hideLabel` on checkout / account fields **deletes** the label (field keeps only a placeholder, no accessible name).
  Hide visually with a `screen-reader-text` class instead.
- Every non-radio `woocommerce-form-field` renders **two `id` attributes** (Woo key + Bricks element id) – invalid HTML.
  Do not target fields by the Bricks id in tests or JS; use `name` or `data-script-id`.
- Checkout v2 coupon row printed the amount twice and kept the coupon hint after applying (cause not isolated).
- Some v2 labels are untranslated in non-English locales; set your own text in the controls.

## States and testing
- Cart: `cart`, `empty`. Checkout: `checkout`, `login` (needs guest checkout and registration off), `pay`
  (`order-pay`), `thankyou`, `receipt` (only with a receipt-page gateway). Account: 13 states. 2.4.6 has no
  order-withdrawal state element (only tag and condition).
- Preview settings (`previewMode`, `previewOrderId`, `notice.previewType`) affect the builder only.
- Payment / shipping radios are visually hidden (`brx-a11y-hidden`); in browser automation click the `<label>`.
- A guest's order-received page works without a session for 10 minutes (Woo grace period), then asks for the billing
  e-mail.
- Product templates: `product-title` defaults to `h1` – set `tag` to `h2`/`h3` inside loops.
