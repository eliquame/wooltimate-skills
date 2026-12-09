# 13 – Popup layout and small patterns (measured)

Measured on Bricks 2.4.6 + WooCommerce 11.3 (2026-12), product page / cart / checkout round. Popup conditions, open /
close interactions: 06.

## Popup layout
- The popup is a flex **column**: `popupJustifyConent` (sic – Bricks' typo, missing "t") = **vertical** position,
  `popupAlignItems` = **horizontal**.
- Side panel: `popupJustifyConent:"center"` + `popupAlignItems:"flex-end"`, `popupPadding:0`.
- Remove the white content box: `popupContentWidth:"auto"`, `popupContentPadding:0`, transparent
  `popupContentBackground`.
- A `block` as the opener button: `tag:"custom"`, `customTag:"button"`, attributes `type=button`,
  `aria-haspopup=dialog`; `_width:"auto"`, `_direction:"row"`.

## Small patterns
- **ACF repeater loop:** `query.objectType:"acf_<repeater>"`, sub-field tags `{acf_<repeater>_<sub>}` (02). Woo
  product loops: `upSells`, `relatedProducts`, `crossSells`.
- **Hide an empty slider section** with CSS on the section class: `&:not(:has(.splide__slide)) {display:none}` – works
  where a `{query_results_count}` condition is not available.
- **Sticky bar that appears after the hero:** interactions `enterView` / `leaveView` on the hero set / remove
  `data-visible` on the bar; style the visible state in the class's sub-selector (`&[data-visible]`).
- **Rating stars:** `product-rating` `starColor` / `emptyStarColor`; `reviewsLinkTextSingle` / `reviewsLinkTextPlural`.
- **`button` `style:"primary"`** takes the theme colour – for an own look use a class and `style:null`.
- **Downloaded SVG icons** often carry a white `stroke` / `fill`: replace with `currentColor` on every new icon, so the
  element colour applies.
- **Not built yet / placeholder:** a `feature-placeholder` class with a "PLACEHOLDER" label in `::before` keeps unfinished
  blocks visible to the team and easy to find.
- `text-basic` cannot carry a loop; v2 Woo elements' own preset background / radius / margin override a class (12).
