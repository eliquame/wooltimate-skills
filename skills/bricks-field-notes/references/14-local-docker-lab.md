# 14 – Local Docker lab for Bricks / WooCommerce (measured)

Measured on Windows 11 + Docker Desktop + Git Bash, official `wordpress` image, Caddy as TLS proxy (2026-12). Only for
local test sites you own – none of this belongs on a live server.

## HTTPS on a local Docker WordPress
- **TLS proxy in its own container** (Caddy → WordPress:80): WordPress knows the request was HTTPS only from
  `X-Forwarded-Proto`. In `wp-config`: `if (… 'https' === $_SERVER['HTTP_X_FORWARDED_PROTO']) $_SERVER['HTTPS']='on';`
  (inside Compose `WORDPRESS_CONFIG_EXTRA` write `$` as `$$`). Without it: redirect loop / mixed content.
- **Loopback:** WordPress calls its own `home` URL (WP-Cron, Site Health, Action Scheduler). With the proxy in another
  container, `localhost:<port>` inside the WordPress container is not the proxy – serve HTTPS there too (Apache mod_ssl,
  a self-signed certificate is enough: WP does not verify its own loopback, `https_local_ssl_verify` is false). The
  alternative `network_mode: service:<proxy>` does not work when the proxy sits on an internal-only network.
- **mod_ssl without a custom image:** a start script whose name begins with `apache2` (`command: ["apache2-mylab"]`) –
  the official `docker-entrypoint.sh` then still prepares WordPress, and the script runs `a2enmod ssl`, writes the
  certificate and ends with `exec apache2-foreground`.
- **Caddy local CA:** `local_certs` + `skip_install_trust` + a `caddy_data` volume (otherwise a new root on every
  restart). Root: `/data/caddy/pki/authorities/local/root.crt`. Windows curl (Schannel) fails with "revocation status
  unknown" even with `--cacert` – not a certificate error: add `--ssl-no-revoke`.
- **`WP_HOME` / `WP_SITEURL` constants** lock Settings > General. Switch scheme in the constants +
  `wp search-replace 'http://…' 'https://…' --precise --skip-columns=guid` (Bricks data is serialised; `--precise`
  handles it). Bricks' HTTPS notice still reads the `siteurl` **option** (10).
- Renaming the admin login: `wp user update --user_login` is refused by WordPress; use `$wpdb->update` on `users` +
  `clean_user_cache()`.
- A pending admin-e-mail change (`new_admin_email` + `adminhash` options) with no mail to confirm it:
  `update_option('admin_email', …)` and delete the two options.

## Mail
- With a `localhost` host the default sender is `wordpress@localhost`, which PHPMailer rejects: **every WordPress core
  mail fails silently** (admin e-mail confirmation, password reset, new-user notice) – `wp_mail()` returns false,
  `wp_mail_failed` says "invalid address (From)". WooCommerce and Bricks form mails set their own sender, so they hide
  the problem. Fix: a small mu-plugin with a `wp_mail_from` filter (only when the sender ends in `@localhost`), mail
  catcher (e.g. Mailpit) as SMTP.

## Finding a PHP error
- `diag-error-log` (and `debug.log`) is empty without `WP_DEBUG_LOG`; the fatal is on the container's stderr:
  `docker logs --since 15m <wordpress container> 2>&1 | grep -E 'Fatal|Warning'`.
- Read the source line: `MSYS_NO_PATHCONV=1 docker exec <container> sed -n '<a>,<b>p' <file>` (Git Bash would otherwise
  rewrite the container path).

## Server-side render check (drafts and BU elements the preview skips)
A throw-away CLI script in the container (`/tmp`, delete afterwards): `wp-load.php` → `wp_set_current_user(<admin id>)`
→ `WP_Query(['p'=>ID, 'post_type'=>'any', 'post_status'=>'any'])` → `setup_postdata` →
`\Bricks\Frontend::render_data(get_post_meta(ID, BRICKS_DB_PAGE_CONTENT, true))`; then
`\Bricks\Assets::generate_inline_css(ID)` (element CSS) and `\Bricks\Background_Images::preload()` (head preload).
Count with `grep -o "brxe-<element>" | wc -l`; check stderr and `docker logs`. Limits: cart / checkout elements have no
Woo session (empty); pagination URLs follow the CLI `REQUEST_URI`.

## Measurement trap: shared `/tmp`
- Parallel Claude sessions on one Windows machine share Git Bash `/tmp`: `curl -o /tmp/p.html` in one session was
  overwritten by another session's page (foreign headers, another site's title) – a false alarm that "the 404 template
  took over every page".
- Always write measurements to the session's own scratchpad, as a `C:/…` path (Windows curl does not understand
  `/c/…` with `MSYS_NO_PATHCONV=1`). When a result looks impossible, confirm with a second source (`curl -v` headers,
  the MCP's `theme-layout-sources`).

## Backups before destructive steps
- In a Compose lab the DB service is often named `database`, not `db` – check `docker compose ps`.
- `wp db export -` (to stdout, redirected on the host) is the reliable path.
- **Check the backup's size before the destructive step:** in one round a 0-byte backup was taken and the
  destructive setup ran anyway.
