# WordPress traps in own code, imports and measurements

**When to read:** before writing or reviewing PHP for the person, moving content between two sites, or measuring a change
on a test copy. Measured on WordPress 7.2 unless stated otherwise; shop-specific traps: `references/14`.

## Queries, options, hooks
- `post__not_in` is ignored when the query also has `post__in`: take the ids out of `post__in` (nothing left:
  `array( 0 )`, else everything shows).
- `add_option()` is no lock and no "only once": it writes with `ON DUPLICATE KEY UPDATE`, so two first requests at once
  overwrite each other. Use `INSERT IGNORE` (one affected row = yours), then drop the `options` cache of the name and of
  `notoptions`.
- A batch REST request (`/batch/v1`) hides the inner route: `$wp->query_vars['rest_route']` only says batch. Track the
  running route with `rest_request_before_callbacks` / `rest_request_after_callbacks` (a stack).
- `WP_Block_Patterns_Registry::get_all_registered()` runs every pattern file of the theme and plugins. Called on `init`,
  every visitor's page pays for it (measured: ~55 extra queries per page). Call it where patterns are needed (the
  editor's REST request). The command-line count of it lacks the patterns loaded from the remote pattern directory
  during a REST request (measured 143 vs 195): count through REST.

## Imports and moves
- A command-line import without a user that may post any HTML cuts term descriptions (headings and other tags go):
  WordPress filters them (`pre_term_description`). Compare headings, source against target.
- The public REST `content.rendered` is plain HTML without blocks: read the raw content (`context=edit`, a logged-in
  request), rewrite image and record ids, check the blocks are valid in the editor.
- An import tried only on items that exist already never runs its "create" branch: "0 new, all green" can hide a fatal
  error on the first new item. Test with a really new one.
- WordPress 7.2 reorders HTML attributes alphabetically when it filters post HTML: compare two texts after ordering the
  attributes, or a move looks changed everywhere.
- **A script without a user (`wp eval-file`, no `--user`) that creates the theme's user styles post** leaves it without
  its `wp_theme` term: WordPress applies `tax_input` only for a user who may assign the terms. WordPress then does not
  find the post and creates a new one at the next call – design changes look "not applied". Run such scripts with
  `--user=<admin>` (or `wp_set_current_user()` first); afterwards check the styles posts: one published
  `wp_global_styles` per theme, tagged.

## Measuring on a test copy
- After a plugin is deactivated, Action Scheduler switches to its migration mode for a while: every page runs several
  queries more. Compare numbers only when the option `action_scheduler_migration_status` is `complete` again.
- A theme switch and back is not free: it rewrites the old theme's `theme_mods_<slug>` option and `theme_switched`. Read
  both before, compare after.
- **A test switch in a cookie fails silently when a consent plugin runs:** it deletes unknown cookies after the first
  page, so later requests run with the real setting and a "protection lets it through" result is false. Send the switch
  as a request header (browser test: `setExtraHTTPHeaders`, server: `$_SERVER['HTTP_X_…']`) and let the server log
  whether it arrived on the deciding request.
