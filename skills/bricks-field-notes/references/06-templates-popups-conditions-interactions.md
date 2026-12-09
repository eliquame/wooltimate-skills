# 06 – Templates, popups, element conditions, interactions (measured)

Measured on Bricks 2.4.6 (2026-12). Read `bricks:bricks-templates-conditions`, `bricks:bricks-popups`,
`bricks:bricks-headers-footers`, `bricks:bricks-element-conditions`, `bricks:bricks-interactions` first.

## Element conditions
### `<` and `>` are destroyed for non-admin savers (high impact)
- When the saving user lacks `unfiltered_html` and code-execution rights (any normal editor, every AI-agent role),
  Bricks runs kses over **every** setting on save (`security_check_elements_before_save`). `compare:">"` is stored as
  `&gt;` and the condition **never matches – the element silently disappears**. `_cssCustom` is exempt; condition
  compares are not.
- Safe forms: `==`, `!=`, `empty`, `empty_not` (`> 0` → `!= 0`; `< 1` → `== 0`; `< 100` → `!= 100`). An admin with
  code rights can still save `<` / `>`.

### Other condition facts
- Outer array = OR groups, inner array = AND conditions:
  `[[{key:"weekday", compare:"<=", value:"5"}, {key:"time", compare:">=", value:"08:00"}], [{key:"user_role",
  compare:"==", value:["administrator"]}]]`. `<=` works although the ability schema enum omits it (same kses caveat).
- **An unknown condition key hides the element** (fail-closed) with no builder warning – a typo makes content vanish.
- Dynamic-data condition: `{key:"dynamic_data", dynamic_data:"{acf_flag:value}", compare:"==", value:"1"}`.
- Measured core keys include: browser, current_url, date, datetime, dynamic_data, featured_image, operating_system,
  post_author, post_date, post_id, post_parent, post_status, post_title, referer, time, user_id, user_logged_in,
  user_registered, user_role, weekday, `woo_product_*` (category, featured, new, purchased_by_user, rating, sale,
  sold_individually, stock_management, stock_quantity, stock_status, tag, type), `woo_checkout_login_step_needed`,
  `woo_checkout_needs_shipping`, `woo_order_has_status`.
- Custom condition keys (registered in PHP) may be rejected by the dedicated condition-update ability (it validates
  against core + Woo keys only); writing them together with the element works.

## Templates
- Valid types: header, footer, content, section, popup, archive, search, error, password_protection, wc_archive,
  wc_product, wc_cart, wc_cart_empty, wc_form_checkout, wc_form_pay, wc_thankyou, wc_order_receipt, and the
  `wc_account_*` family (dashboard, orders, view_order, downloads, addresses, form_edit_address, form_edit_account,
  form_login, form_lost_password, form_lost_password_confirmation, reset_password, payment_methods,
  add_payment_method). The key is `type`, not `templateType`.
- Condition shapes: `{main:"any"}`, `{main:"ids", ids:[…]}`, `{main:"postType", postType:["product"]}`,
  `{main:"terms", terms:["product_cat::<id>"]}` (**singular items** in those terms),
  `{main:"archiveType", archiveType:["term"], archiveTerms:["product_cat::<id>"]}` (+ `archiveTermsIncludeChildren`,
  `"product_cat::all"`) for **archives**, `{main:"search"}`, `{main:"error"}`; `exclude:true` to exclude.
  `{main:"terms"}` on an archive template has no effect and nothing warns.
- **Safety:** create new headers / footers / single templates **as drafts without conditions**; with a condition a
  published template immediately replaces the live one. A draft is never used by Bricks.
- Template preview context: `settings:{templatePreviewType:"single", templatePreviewPostId:<id>}` (archive:
  `templatePreviewType:"archive-term", templatePreviewTerm:"category::<id>"`).
- Inserting a section template **copies** the tree (new ids, no link). A template *element* is a live reference that
  renders only while the template is published. Templates containing a Code element cannot be copied by users without
  code rights – duplicate them in wp-admin.
- Archive product loop on a Woo archive template: `query:{objectType:"post", is_archive_main_query:true}`.

## Popups
- A popup is rendered into the page only where its **display condition** matches; without a condition (or as a draft)
  the opener button opens nothing, and the opener-side warning does not say so.
- Open: interaction `{trigger:"click", action:"show", target:"popup", templateId:<popup id>}`.
- Close button inside the popup: `{action:"hide", target:"popup", templateId:<the popup's own id>}` – **not**
  `target:"self"`.
- Page-level triggers (scroll %, exit intent) live in the popup template settings `template_interactions`.
- Popup settings: `popupCloseOn` is `backdrop|esc|none` ("both" = key absent); limits `popupLimitTimeStorage` (hours),
  `popupLimitSessionStorage`, `popupLimitLocalStorage`; `popupBodyScroll`, `popupAjax`.

## Interactions
- Toggle attribute / class: `{trigger:"click", action:"toggleAttribute", target:"self", actionAttributeKey:"class",
  actionAttributeValue:"is-active"}`.
- Scroll to: `{action:"scrollTo", target:"custom", targetSelector:"#my-id", scrollToOffset:"80"}`.
- Storage counter: `{action:"storageCount", storageType:"localStorage", actionAttributeKey:"<key>"}`; remove:
  `storageRemove`. Show on stored value: hidden element + `{trigger:"contentLoaded", action:"show", target:"self",
  interactionConditions:[{conditionType:"localStorage", storageKey, storageCompare:">=", storageCompareValue:"3"}],
  interactionConditionsRelation:"and"}` – nobody validates the inner condition; check in a browser.
- Load more: `{action:"loadMore", loadMoreQuery:"<loop element id>"}`.
- Interactions on a loop element run **per item** (`target:"self"` = that card). Whether a dynamic tag in
  `animationDelay` resolves was not measurable; a CSS `animation-delay: calc(var(--i) * 100ms)` is the safe route.
- **Validation differs by write path:** the dedicated interaction ability validates trigger / action / required keys;
  element-add / page-create with embedded `_interactions` saves anything (an invalid `trigger` is stored silently).
  Use the dedicated path for new action types or verify afterwards.
- Interactions cannot be stored on global classes through the Abilities API (they can be read as inherited).
- CSS attribute selectors (`[data-x]`) in `targetSelector` may be refused by shortcode guards in AI tooling; use a class.
- "JavaScript (Function)" action calls a `window` function (`jsFunction`, dotted paths allowed); `%brx%` in
  `jsFunctionArgs` passes `{source, target, …}`. No PHP hook adds triggers or actions.
- Frontend events measured: `bricks/accordion/open|close` (`elementId`, `openItem|closeItem`),
  `bricks/form/submit|success|error` (`elementId`, `formData`, `res`).

## Navigation menus
- `nav-nested` needs its scaffold child: a `block` with `tag:"ul"` and class `brx-nav-nested-items`; dropdowns need a
  `div` `tag:"ul"` with `brx-dropdown-content`; toggles `brx-toggle-div`. The element schema's `nestableChildren` gives
  the exact skeleton.
- `nav-menu` takes `menu:"<menu id>"` (string works).
