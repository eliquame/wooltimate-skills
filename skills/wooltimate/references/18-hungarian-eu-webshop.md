# Hungarian and EU webshop specifics

**When to read:** setting up or reviewing a shop that sells in Hungary or the EU – store settings, VAT, shipping,
pickup points, invoicing, legal pages, accessibility, filters, speed targets. Tool use: guide `woocommerce` and
`references/14-woocommerce-store-traps.md`. This is not legal advice: anything marked "(verify current law)" must be
checked with the shop's legal adviser before it is presented as a requirement.

## Store settings for a Hungarian shop (measured on WooCommerce 11.3)
| Setting | Typical value | Result |
|---|---|---|
| Currency, position | HUF, `right_space` | `27 990 Ft` (non-breaking space before `Ft`) |
| Thousand separator / decimal separator / decimals | space / `,` / 0 | |
| Selling / shipping countries | EU countries / Hungary only (if it ships only at home) | |
| Taxes | on; prices entered **gross**; shown gross; itemised tax lines | |
| Standard rate | 27 % named "ÁFA" for HU, applied to shipping too | |
| Units | kg / cm | |
All through `woo-settings-update` / `woo-tax-rate-create` – store-wide, value changes need a yes. Write them in one
reviewed batch, then check a product and the checkout.

## Shipping in a gross-priced shop
- **WooCommerce stores the shipping cost net** when prices are entered gross. A gross 1490 Ft at 27 % VAT is
  `1173.2283` net (1490 / 1.27; keep 4 decimals so the gross rounds back). Show the person both numbers.
- **Free shipping only when the whole cart is free-shipping:** use a flat rate with shipping classes – method `cost: 0`,
  `no_class_cost: <net cost>`, `class_cost_<free class id>: 0`, `type: "order"` (the most expensive class counts) – and
  switch off a `free_shipping` method with a minimum, or a mixed cart could still ship free. Test: free-only cart → 0,
  mixed cart → the cost; check the VAT line of the total.
- A shipping class shown as a badge ("free shipping") is not available as a builder tag or condition out of the box
  (the taxonomy has no UI flag); it needs a custom tag – code, through the approval path.
- A "personal pickup only" class that is not assigned to any product does nothing – check products, not just the class.
- One-country shops: calculators or defaults pointing to another country (a US default) are leftovers – report.

## Pickup points / parcel lockers
- Carrier plugins usually keep prices and credentials in **their own options**, not in the zone method – the zone may
  show an empty cost (`references/14`). Credentials may be autoloaded: report "exists", never the value.
- They can read many options per page (one per courier) – priming: `references/17`.
- Restricting payment methods by shipping method (no cash on delivery at a locker) or by stock state is common child-
  theme / plugin logic on `woocommerce_available_payment_gateways` – look there before saying "WooCommerce does it".
- The order tool shows only the pickup point (provider, point id, name) and label / tracking flags, never the parcel
  number.

## Invoicing plugins (pattern)
- Hungarian shops usually connect an online invoicing service through a plugin, which can be set to issue the invoice
  automatically on an order status change or payment – **a status change on a real order can issue a real invoice**
  (and e-mail it). Read the plugin's settings first; never change a real order's status to test.
- Checkout fields for company name and tax number are typical; the order tool says only whether a tax number was given.
- API keys live in the plugin settings: never read out or written.
- Payment method names, bank-transfer details and some Woo strings may stay English when a translation or a gateway's
  title is missing – the bank details block comes from the gateway's settings, not the page template.
- "Cheque" payment switched on is unusual in Hungary – ask whether it is meant.

## Prices and promotions (EU)
- **Omnibus rule (verify current law):** a price reduction shown to consumers must state the lowest price of the
  previous 30 days. WooCommerce does not track this by itself; a placeholder box ("Omnibus – …") left in a product card
  component is a finding. Ask how the shop meets it before building a sale display.
- **The percentage on the badge:** themes and plugins usually compare the sale price with the regular price. Under CJEU
  C-330/23 (2024) the percentage of an announced reduction is measured against that lowest 30-day price, so the badge can
  overstate the discount. `woo-price-history` (plugin 1.2.15) gives the lowest price where history is stored; show the
  person both numbers – which to print, or a plain "Sale" label, is their (legal) decision.
- Invented reviews are a consumer-protection risk (EU 2019/2161, Hungarian unfair commercial practices rules): on a
  live site Wooltimate AI creates reviews pending; demo reviews only on a test site.
- Structured data must match the shop: a custom stock state (e.g. "coming soon") is exported by WooCommerce as
  `InStock` – a mismatch for search results and merchant feeds; the fix (offer filter) is the owner's choice.

## Legal pages and checkout wording (verify current law)
Typical set for a Hungarian shop: general terms (ÁSZF), privacy notice, company details (impresszum), right of
withdrawal information with the model withdrawal form, cookie notice with a consent manager ("Reject" as easy as
"Accept"), shipping and payment, complaint handling. The order button text: "Fizetési kötelezettséggel járó
megrendelés" or equally clear. Withdrawal can be exercised by any clear statement. Items not confirmed by the
reviewers: the end of the EU online dispute-resolution platform (then the conciliation body's contact is what counts)
and a planned EU "withdrawal button" – mark them "(verify current law)" whenever you mention them. Build the pages;
the text comes from the shop's legal adviser.

## Accessibility – European Accessibility Act
- Applies to consumer e-commerce from 28 June 2025 (micro-enterprise exemption depends on the case – verify current
  law). Reference level: WCAG 2.2 AA.
- Check on shop pages: contrast 4.5 : 1 (brand-colour buttons with white text often fail), target size ≥ 24 px, visible
  focus, keyboard use, form labels and error messages tied to fields, `fieldset` / `legend` with the group's visible
  name on filters, visible label = accessible name (an "Összehasonlítás" button announced as "Compare" fails),
  heading order (one h1, no h1 → h3 jumps, an h1 on the empty cart page too), skip links on, reduced motion respected
  by sliders and animations.
- An accessibility statement with a feedback contact, linked from the footer.

## Product filters that work (public UX research)
- Price: slider plus typed min / max. Within a group OR, between groups AND.
- A result count next to each option; zero-result combinations greyed out, never a dead end.
- Active filters as chips plus "Clear all"; the filter state in the URL (back button, sharing).
- Mobile: a labelled "Filters" button opening a sheet / full screen with a "Show N products" button; touch targets
  ≥ 44 px. Sorting separate from filtering.
- Filter option labels translated (a rating filter reading "Rated 3 out of 5" is an untranslated WooCommerce string).

## Core Web Vitals targets (75th percentile of real visits)
| Metric | Good | Poor |
|---|---|---|
| LCP | ≤ 2.5 s | > 4.0 s |
| INP | ≤ 200 ms | > 500 ms |
| CLS | ≤ 0.1 | > 0.25 |
Field data comes from outside tools (Search Console / PageSpeed), not from Wooltimate AI; a local copy's numbers are not
visitor numbers. Shops usually struggle with INP (third-party scripts, large DOM, filter and cart interactions).
How to improve: `references/17`.
