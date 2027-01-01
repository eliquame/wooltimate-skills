# 20 – Woo v2 cart, checkout, multistep: from setup to a placed order (recipe + traps)

Four vendor lessons (made on Bricks 2.4.3) rebuilt and measured on Bricks 2.5.1 + WooCommerce 11.4.2, Hungarian shop,
2026-12-31: real guest and returning-customer orders; a virtual cart was walked through the steps but not ordered.
Element reference: file 05. Layout: file 12. The builder was opened live and the wizard's Setup was really run for all
five areas on 2027-01-01 (section 8).

## 1. Before anything
1. Bricks → Settings → WooCommerce, four switches: advanced modular elements, "Notice", "Checkout coupon", "Checkout
   login" elements. The generated trees use all four. The three element switches turn off WooCommerce's native output,
   so a page **without** the matching Bricks element then shows no notices / coupon / login.
2. The page must be the one assigned in WooCommerce (cart, checkout, my account); elsewhere the elements are not
   offered.
3. **Setup replaces the page content.** Record the page's current content and get a yes first; what can be undone and
   how: section 8.
4. Two ways to the same tree:
   - **Woo Setup Wizard** (a person, `manage_options`): Cart / Checkout / My account → *Advanced (v2)*, for checkout
     also *Advanced multistep (v2)* → Setup → Confirm. No classic Woo templates needed. Every area is an accordion
     with a Ready / Pending badge. The *One-click setup* button is there **even on a finished page** marked Ready – it
     replaces your design. **Check the type before you click** (section 8).
   - **By hand:** Section → `Cart (v2)` → select the *state* element → *Insert a structure* → Generate. It **appends,
     never overwrites**: measured, each click adds one more block, placed **above** the existing content. Checkout has
     a "Generate as multistep" checkbox.
5. Through Wooltimate AI: `bricks/get-woo-setup-status` and `bricks/plan-woo-setup` (send `mode: "advanced"`, the
   default is classic; multistep: `presetOverrides: {"checkout": "checkout-v2-multistep"}`) read and plan; the run
   itself is blocked on purpose – ask the person to click Setup, then do all the design with element writes.

## 2. States: one element, several screens
| Parent | States |
|---|---|
| Cart v2 | filled, empty |
| Checkout v2 | checkout, login required, thank you, pay, order receipt |
| Account v2 | 13, plus `order-withdrawal` when WooCommerce's order-withdrawal feature is on |

- The builder's STATE / SWITCH only chooses what you **edit**. SWITCH selects the parent element; pick the state in
  the left panel. The structure panel then lists only that state, so "my elements are gone" usually means another
  state is open. On the site WooCommerce decides. State elements print no wrapper, so styling the state wrapper itself
  does nothing – style the block inside.
- Style **every** state. The one people forget is empty cart, then login required and failed order.
- Each checkout and account state has its own Header / Footer choice (inherit / enable / disable; effect not tested):
  a checkout without the menu, but a thank-you page with it, needs no second template.
- The builder shows sample products and sample notices. Judge numbers, conditions and notices on the site only.

## 3. Cart v2
Edits from the lesson, all confirmed: delete `Product excerpt`; delete `Coupon total row` when one coupon at a time is
allowed (the coupon row stays); make `Details wrapper` a card (background, 24px padding, 8px radius). Keep: the
`Dynamic fragment` around the free-shipping bar, `Cart item data` (variations), the `cart_totals` class, hook texts.

**Empty state:** heading, one sentence, shop button (48px bottom margin), `Products` element with 4 columns / 4
products, out-of-stock hidden. The preset has no heading at all – make it the page's `h1` if nothing else is.

Measured: +/-, coupon, wrong coupon, remove, undo and the switch to the empty state all run **without a page reload**
(about 2–3 s locally). Totals, bar and shipping row follow.

### Free shipping does not switch by itself
| Zone order | After passing the limit |
|---|---|
| flat rate first, free second | bar disappears, but the cart **still charges** the flat rate |
| free shipping first | switches to free at once; back to flat rate when the total drops |

The cart has only a *row* with the chosen method, no selector, so the customer cannot fix it there. Put free shipping
**above** the paid method in the zone and test crossing the limit in both directions. A percentage coupon can push the
total back under the limit (21 970 − 10 % < 20 000: flat rate and bar return) unless the method ignores discounts.
Tell the shop owner; it is their business rule.

## 4. Checkout v2
Order of work: `Checkout login` → *Toggleable form* on (358px → 55px high) → fields → field style on the state →
`Place order` → thank-you state → real order → e-mail.

### Removing a field: two places, different effects
| Done | Result |
|---|---|
| removed on the state (*Remove unwanted fields*) only | field gone from the page and from validation; the element prints nothing – delete it to keep the tree clean |
| element deleted only, field **required** | **dead end**: "City is required" on submit and no field to fill. Nobody can order |
| both | correct |

So: registry first, element second – never the element alone. Two elements with the same `fieldKey` print the field
twice; *Check checkout fields* on the state finds both faults (measured): "Missing fields" + *Generate missing
fields*, "Duplicate fields" + *Remove duplicate fields*. A regenerated field lands at the **top of the state, outside
the billing block** – drag it back. After removing duplicates the old message stays until you press the check again.
Before removing phone, ask whether the courier or the invoicing needs it.

### Field order
The preset puts "Apartment" last; move it under the street. The preset order is fixed and **ignores the country's
order**: on a Hungarian shop it prints given name before family name and city before postcode. Set family name, given
name, country, postcode, city, street by hand – otherwise the first error also focuses the second field.

### Styling
- Fields: on the **state**, `commonFieldStylesInputBorder`. Country / state dropdowns need the same value again in
  `commonFieldStylesSelect2Border` (measured: without it they stay grey and 4px).
- Button: own controls `buttonBackgroundColor`, `buttonTypography`, `buttonBorder`, `buttonWidth`.
- Thank-you heading: `Thank you! Order #{woo_order_number} is confirmed` – resolves on the real page; order tags are
  empty or raw in the builder. Keep the heading's "status is not failed" condition.
- The terms checkbox appears only when a terms page is set in WooCommerce. Check it before launch.

## 5. Multistep checkout
Six steps: account-login, customer-info, shipping, extras, order-review, payment. Navigation items bind to steps **by
position**, not by id: add, delete or reorder a step and its item together.

**Always do these two things; the preset does neither:**
1. `validateBeforeLeave` on customer-info and shipping (on the last step WooCommerce itself checks the order). Off
   (default), a visitor walks to Payment with empty fields, gets the list of errors on submit and is thrown back to
   step 2.
2. `tag: "button"` on every Next / Back / Skip button. The preset prints `<span role="button" tabindex="0">`: focus
   lands on it, but **Enter and Space do nothing**, so a keyboard user cannot pass the first step. With `tag:
   "button"` both keys work and nothing is submitted.

Measured with validation on:
| Action | Result |
|---|---|
| Next with empty fields | stays, fields red, first one focused; **no message text** (05) – add a short hint |
| malformed e-mail | stays, e-mail focused |
| Back with empty fields | always works |
| "Other address" ticked, empty | shipping step blocks; unticked: passes |
| Enter in a text field | acts as Next (on the last step it places the order – from the source) |
| order without terms | blocked by WooCommerce, terms focused |
| `autoFocusFirstField` | works on Next too (2.4.6: only on page load) |

**Conditional steps:** the step **and** its navigation item carry the same condition. Login: logged out **and**
WooCommerce's checkout login reminder on. Shipping: the cart needs shipping. Measured: a virtual product gives 5 steps
without Shipping; after login the page reloads with 5 renumbered steps, saved address filled in, no Back button on the
first. The Back button of customer-info has the login condition too – copy it when you rebuild that step.

Short forms do not need six steps. For a few physical products try the single page first and let the owner choose.

## 6. Order withdrawal (EU)
WooCommerce → Settings → Advanced → Features: order withdrawal (off by default;
`woocommerce_feature_order_withdrawal_enabled`). On, Account v2 gets the state (form, review, confirmation). An
account page built **before** needs *Add missing states* on the parent (from the source). URL ending: `withdraw-order`
(on a 404 save the permalinks once). The form opens for guests too (sending it was not tested); logged-in customers
get empty fields too, and the preset puts no link to it on the order page – add one in the footer and the order view.
Whether the text meets the law is for the owner / lawyer.

## 7. Done means
1. Guest, single product: cart → checkout → thank you with the order number, cart empty afterwards.
2. Cross the free-shipping limit up and down; valid and invalid coupon; empty the cart.
3. Submit an empty checkout: every error names a field that is visible.
4. Multistep: Next with empty fields, Back, returning customer, virtual product, **keyboard only**.
5. Order e-mails arrive (local: Mailpit, file 14). Account: orders, view order, addresses.
6. 390px: no sideways scroll, step navigation wraps (208px high with 5 Hungarian labels – shorten them).

Test selectors: quantity `.step-up` / `.step-down`; remove `.cart_item .product-remove` (an `<i>` inside the link);
payment and shipping: click the `<label>`; active step `.brx-checkout-step--active`; login `.login-toggle`. After a
cart action wait for the notice text, not for a fixed time: the request is slow and overlaps with the fragment
refresh.

## 8. What the wizard's Setup really does (measured, 2.5.1)
Each run takes 2–6 s and is **live at once**: pages stay published, new templates are created published.

| Area, type | Writes | Existing templates |
|---|---|---|
| Cart / Checkout / My account, Advanced (v2) | replaces the page's Bricks tree, empties the WordPress content | untouched, also the classic ones left over |
| Cart, Standard (v1) | page + 2 templates (cart, empty cart) | published ones of the same types → draft (from the source; none was published here) |
| Checkout, Standard (v1) | page + 4 templates (from the source) | same (from the source) |
| My account, Standard (v1) | page + 13 templates | same: a second run drafted 13 and made 13 new "(2)" |
| Shop, Single product | 1 template each, page not touched | **not drafted** – old and new are both published |

It also switches on the Notice / Checkout coupon / Checkout login element settings it needs (from the source).

**Three traps**
1. **The preselected type follows the current page.** A page that still holds the WooCommerce shortcode opens on
   *Standard (v1)*: one click on My account made 13 classic templates instead of one v2 page. Click *Advanced (v2)*
   first. The confirm text tells you: "configure … with Account page v2" = v2; "create Bricks templates" = v1.
2. **Shop: the confirm text says existing templates will be drafted; they are not.** The new template also has a
   condition for the shop page itself, which is more specific than an archive condition. Result: `/shop/` showed the
   wizard's plain grid while `/product-category/…` kept the own design. Fix: draft the `[BricksWooWizard]` template,
   or move your conditions. For the single product with equal conditions the older own template kept rendering.
3. **Two confirmations are the only guard.** The second one ("already has Bricks data … Replace content") appears only
   when the page has Bricks content. A shortcode or block page is replaced after the first yes.

**Undo**
- The page had Bricks content: Setup saves a revision with the full old tree. Restore it with `bricks/list-revisions`
  → `bricks/restore-revision {"revisionId", "postId"}`. Measured: tree identical to the original.
- **The WordPress revision restore (`wp_restore_post_revision`) does not bring the Bricks tree back** – no error, the
  page stays as it was.
- The page had only WordPress content (shortcode, blocks): **no snapshot of it is made**; the new revision is already
  empty. Copy `post_content` before Setup. The defaults are `[woocommerce_cart]`, `[woocommerce_checkout]`,
  `[woocommerce_my_account]`; the editor mode must go back to WordPress too.
- Templates: trash those titled `[BricksWooWizard]` that this run made and republish the drafted ones. Nothing does
  this for you, so list the published templates (id, title, type) **before** the run.

**Safe order on a site with a design:** database backup → list templates → note page content → one area at a time →
open the shop, a category, a product, cart, checkout and account as a guest → only then the next area.
