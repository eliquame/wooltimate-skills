# Fluent Forms, Code Snippets, Fluent Snippets

**When to read:** a form must be placed or its submissions checked, or `code-snippet-propose` is used on a site whose
snippet plugin is Code Snippets or Fluent Snippets. The PHP flow, trial, refusals and WPCode: `references/12`; Fluent
Forms privacy rules: `15`. Measured on 1.2.1 with Fluent Forms 7, Code Snippets 4.2, Fluent Snippets.

## Fluent Forms
| # | Gate | Tool | Input -> result |
|---|---|---|---|
| 1 | read | `rest-routes-list` | `{"search":"fluent"}` -> the `fluentform/v1` routes (small). The whole namespace is ~42 KB – avoid it |
| 2 | read | `rest-read` | `{"path":"/fluentform/v1/forms"}` -> forms with id, title, status |
| 3 | read | `block-types` | `{"search":"fluent"}` -> block name **`fluentfom/guten-block`** (the plugin's typo is correct as written) |
| 4 | write | `block-insert` | `{"id":29,"markup":"<!-- wp:fluentfom/guten-block {\"formId\":\"1\"} /-->"}` -> the front end renders `fluentform_wrapper_1` |
| 5 | read | `rest-read` | `{"path":"/fluentform/v1/submissions"}` -> entries; e-mail, nonce and IP inside `response` come back as `[rejtve]` |
- A route that declares no parameters refuses filters (`wooltimate_rest_param` for `form_id`): read the list unfiltered.
- A test submission goes to `admin-ajax.php` with `action=fluentform_submit&form_id=1&data=<one urlencoded string>` incl.
  the form's nonce field from the page; encode `data` **once** (double encoding loses accented text -> "required").
- Creating a form or editing its fields: only `rest-write` (confirmation, no undo) – not measured. Prefer a form the owner
  built in the plugin, then place it with the block. Entries are personal data: counts and statuses unless asked.

## Snippet plugins as `code-snippet-propose` targets
```json
{"tool":"wooltimate/code-snippet-propose","input":{"type":"css","code":".note{border-left:4px solid #c00}","title":"Note box","target":"auto","purpose":"…"},"intent":"…"}
```
- `target:"auto"` picks the active snippet plugin (`code-snippets` or `fluent-snippets`). **Only one snippet plugin
  should be active**; with two, `auto` is ambiguous – ask which to keep, or pass the target explicitly.
- Agent connection: CSS, JS and PHP all end in `approval_required` (`state: waiting_for_admin`) – an admin approves in
  wp-admin; follow it with `approval-get {"approval_id":1}`, cancel with `approval-cancel`. An admin connection runs CSS and
  JS at once (`ok`, change id); PHP asks the person's yes first (on a live site with the number from their phone, 1.2.19), then runs its trial (`references/12`). `wooltimate-context` -> `code_path` tells which.
- **Code Snippets** stores a row per snippet (name `[Wooltimate] <title>`; scope site CSS / site footer JS) and serves CSS and
  JS as separate files – you will not find them by grepping the page HTML; that is normal. In `wooltimate-changes` the
  object is `code-snippets:<id>`.
- **Fluent Snippets** stores each snippet as a PHP file in its own folder (`fluent-snippets:<n>-wooltimate-<title>.php`);
  the JS and CSS appear inline on the front end. Undo: `wooltimate-undo {"change_id":54}`.
- **Named-function trap:** a PHP snippet that declares `function my_fn()` can fatal on a second load or a second copy
  (`Cannot redeclare`). Wrap it in `if ( ! function_exists( 'my_fn' ) )` or use a closure; send updates as a new version of
  the same snippet (`snippet_id`), never a second copy.
- After an approval, read the snippet's state again (`code-snippets-list` / `code-snippet-get`, `approval-get`): an
  approved proposal is not yet proof that it is switched on and acts.
- **Mass cleanup** (many posts / options): one run-once snippet that does the work and is then switched off, with the
  undo kept – not a long row of single `wooltimate-destroy` calls. Show the person what it will touch first.
- `wooltimate-changes` is the heaviest reader (about 5 s, 7 KB) – ask for few rows.
