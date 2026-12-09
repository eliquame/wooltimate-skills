# 01 – Components (measured)

Measured on Bricks 2.4.6 (2026-12). Data model and builder workflow: `bricks:bricks-components`. Only what that skill
lacks or gets wrong is here.

## Creating and updating
| Fact | Consequence |
|---|---|
| Creating a component **regenerates element ids**. `connections` keys and `parent:cid_<root>:prop_<id>` references are remapped. | Take ids from the response, not from what you sent. |
| An element id **inside a dynamic tag** (`{query_results_count:loop01}`) is **not** remapped. | Read the component back and fix such references with an update. |
| Updating a component **keeps** new element ids you supply. | Give your own ids in updates. |
| Extracting elements into a component creates **no properties**; texts stay fixed. | Add properties in a second update. |
| Every component / class / palette write bumps **one site-wide design-system version**. | Re-read version + digest right before each update; parallel writers collide. |
| Changing only the element tree of a component applies to every instance immediately. | Treat it as a global change. |
| Circular nesting (A contains an instance of B, B of A) is **accepted** by the Abilities API update (Bricks bug). | Before nesting, read the inner component and make sure it does not contain the outer `cid`. Rendering can recurse without end. |

## Property types and instance values
| Type | Definition (in `properties[]`) | Instance value |
|---|---|---|
| text | `{id, label, type:"text", default, connections:{<elId>:["text"]}}` | `"Any text"`; dynamic tags allowed and resolve per loop item |
| editor | `type:"editor"`, connection `["text"]` | HTML string |
| image | `type:"image"`, connection `["image"]` | `{id, url, size}` |
| link | `type:"link"`, connection `["link"]` | `{type:"external", url}` |
| select | `type:"select"`, `options:[{label, value}]` | the option `value` |
| icon | `type:"icon"` | `{library, icon}` |
| class | `type:"class"`, `multiple`, `replace` | class id; presets store the **preset option id**, not class ids |
| query | `type:"query"` | a query object, applied per instance (also per Gutenberg block) |

- Groups: `propertyGroups:[{id, label}]`, property `group:<id>`. Variants: style keys `<key>:variant-<id>`, instance
  `variant:"variant-<id>"`. Slots: `{name:"slot"}` in the definition, `slotChildren:{<slotId>:[…]}` on the instance
  (children are stored under the instance; a "requested N, actual N+k" count mismatch is expected).
- **A connected property without a default empties the control on every instance** (image, gallery, icon, link →
  no image, no icon, button renders as `<span>`). Always give connected properties a default. The docs mention it in
  passing ("if left empty, no setting will be applied").
- **Dynamic image / gallery / link values on an instance count as code.** `{"useDynamicData":"{featured_image}"}` as an
  instance property value is refused for users without code-execution rights (`useDynamicData` is on the component
  code-key list). Put the dynamic value into the component definition instead and do not connect a property to that
  control. Text properties with `{post_title}` are fine.
- Adding a `query` property to an existing component that already contains nested instances with parent-property
  references can be refused as code-sensitive. Order that works: create the query property first, nest the instance
  afterwards.
- Class presets without `replace:true` merge with the element's own classes (verified in HTML).
- A toggle property mapped to `_hideElementFrontend` removes the element from the HTML entirely.

## Context inside components
- Tags in the definition, in text property values and in slot content resolve against the **host document or current
  loop item**: the page on a page, the loop item in a loop, the product in a single-product template.
- **Loop ids inside components get a runtime suffix** `<elementId>-<instanceId>`. `{query_results_count:<elementId>}`
  therefore returns 0 inside a component; use `{query_results_count}` (no id) inside the loop.
- Interactions on component elements are emitted per loop item with the runtime id.

## Components as Gutenberg blocks
- Block name: `bricks-components/<id>` only when the id matches `^[a-z][a-f0-9]{5}$`; otherwise
  `bricks-component-ids/id-<hex of id>` (id `4fc72c` → `bricks-component-ids/id-346663373263`). Use the name the editor
  registers.
- Attributes: `componentId`, `blockId`, `variant`, `properties` (same shape as instance properties, incl. `query`),
  `_preview`, `align`. Tags in block property values resolve to the post that contains the block.
- Plain Gutenberg content (a core paragraph with `{post_title}`) is **not** parsed for Bricks tags; only component
  blocks are.
- The global setting "components in block editor" (manual / all) is admin-only; the per-component `blockEditor` flag is
  a normal component write. The `[bricks_component id=""]` shortcode is always registered but gated by that setting.

## Which reuse mechanism
| Need | Use | Measured behaviour |
|---|---|---|
| Same content everywhere, edited once | component without properties | renders identically; tags still follow the host |
| Same structure, per-use content | component with properties / slot / variant | per-instance values |
| Starting copy that will diverge | insert a section template | copied tree, no link back |
| Live reference to a section | template element | renders only while the template is **published** |
| Shared look only | global class | no structure sharing |

**Cost:** from about 2 instances a component is cheaper to write than repeated raw trees (6 instances: ~45 % fewer
tokens, and later design changes are one update). Below 2 instances the raw tree is cheaper.
