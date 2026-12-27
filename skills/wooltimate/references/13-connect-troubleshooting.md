# Connecting and keeping the connection

When to read: the Wooltimate AI server does not connect, every call fails with HTTP 401 / 403 / 404 / 503, the tools
vanished, or the site moved / switched to HTTPS. The client's own "Allow" prompts are not a plugin problem – see
SKILL.md "First steps". Measured on plugin 1.1.x; the site admin's **connection check** (wp-admin → Wooltimate AI →
Diagnostics → Connection check) names most causes – ask the person to run it and read you its red lines.

## Never
- Ask for, paste or store the connection code (Application Password) in chat, files or URLs; it belongs in the
  connect script's own secret store. Never edit a client config to put a secret in it.
- "Fix" a refusal by connecting another MCP server, the adapter's default server, or a REST client to the site.
- Change WordPress, server or security-plugin settings yourself – these are the person's / host's steps.

## Before the first connection
- **HTTPS is required.** WordPress offers Application Passwords only over HTTPS (or on a local site whose
  `WP_ENVIRONMENT_TYPE` is `local`). Without them no connection can be created.
- **The code is shown once.** Lost or leaked: the admin revokes that connection and creates a new one, then runs the
  connect script again. It cannot be shown again. In wp-admin, do the connect steps before submitting any other form
  on the page – the box with the code disappears.
- **Cloud vs local client.** claude.ai and custom connectors start on the internet: they need a public HTTPS address.
  A `localhost`, private-IP or plain-HTTP site works only from a client on the same computer (Claude Code). Claude
  Desktop's Chat tab on such a site goes through the plugin's local relay (the connection check gives the one-line
  install command per OS); if the relay is wrong, its only tool `wooltimate-connection-status` says why.
- **Multisite is not supported:** on a network the plugin does not start (an admin notice says so).
- **MCP Adapter ≥ 0.7.2** must be the copy that runs (see "Tools vanished" below).

## HTTP answers
| Answer | Cause | What the person does |
|---|---|---|
| 401 `incorrect_password` | connection revoked or mistyped | new connection, run the connect script again |
| 401 `invalid_username` | the agent user is gone | admin creates the connection again |
| 401 `application_passwords_disabled` (`_for_user`) | Application Passwords off for the site / this user – usually a security plugin | allow them for the agent user in that plugin |
| 401 with no code, fresh code | the host strips the `Authorization` header, or a two-factor plugin blocks it | host / admin: pass the header to PHP (Apache `SetEnvIf Authorization`, Nginx `fastcgi_param HTTP_AUTHORIZATION`); exempt Application Passwords from 2FA |
| 403 bare HTML page (not WordPress JSON) | a firewall / WAF in front of the site | allow `/wp-json/wooltimate/` (and `?rest_route=/wooltimate/`) for the client |
| 403 `wooltimate_agent_scope` | the agent account was used outside the MCP route | use it only for the MCP endpoint |
| 403 `wooltimate_connection_not_allowed` | the connection has an IP allow-list and this address is not on it | admin updates the list (behind a proxy: the trusted proxy setting) |
| 403 `wooltimate_connection_unknown` | the Application Password was not made by Wooltimate AI | create the connection in Wooltimate AI |
| 403 `wooltimate_site_moved` | the database was copied to another address | admin confirms the new address |
| 403 `wooltimate_foreign_override` | other code overrides Wooltimate AI's safety decisions | stop; admin runs the connection check, removes that code |
| 404 `rest_no_route` / HTML 404 | `/wp-json/` blocked or pretty permalinks off | the same endpoint answers at `?rest_route=/wooltimate/mcp`; the connect script tries it |
| 404 with a JSON-RPC body mid-session | the MCP session expired (measured) | reconnect / restart the client session |
| 503 `wooltimate_mcp_paused` | paused by an admin (admin bar or settings), by a wp-config constant, or because the settings are damaged (fail closed) | admin resumes; a wp-config pause can only be removed in wp-config |
| 503 `wooltimate_mcp_off` | switched off in wp-config | admin removes the constant |
| an HTML page where JSON was expected ("not valid JSON"), often 503 | the site is in maintenance: an update is running, a `maintenance.php` drop-in or a maintenance / coming-soon plugin | wait a few minutes; before you repeat a write, look in `wooltimate-changes` whether it ran; if it stays, the person checks the plugin or a leftover `.maintenance` file |

Inside a working session the same states appear as refusals (`paused`, `site_moved`, `foreign_override`) – the
`10-levels-approvals-refusals.md` map applies.

## Caches, proxies, noise in front of the endpoint
- The MCP route sends `no-store` and the usual page-cache / CDN bypass headers and switches PHP notice output off.
  If the connect script still reports a **cached or non-JSON answer** (`X-Cache` / `CF-Cache-Status` hit, `Age > 0`,
  HTML before the JSON), the page cache or CDN must exclude `/wp-json/wooltimate/` and `?rest_route=/wooltimate/`.
- A PHP session started on every request (`session.auto_start`, or a plugin) makes MCP calls wait or time out while
  the site is open in a browser – the connection check names it.
- A slow local site (Docker file sharing): the first connect can take ~20 s while the client probes protocol versions
  (measured with Claude Code); later calls are normal.

## Address changes (domain, http → https)
- The client keeps the address it loaded at start; "reconnect" does not reread its config. A redirect does not help:
  Node-based clients drop the `Authorization` header on a redirect, so the site sees an empty user (401). The header
  helper refuses to hand the secret to a different address, and the client then reports a misleading "rejected the
  credential from its headersHelper".
- Fix: change the client's address, the saved address of the connect script and the project's `.mcp.json` **together**
  (or run the connect script again with the new address), then fully restart the client.
- A request to an old domain is answered but flagged: `wooltimate-context` warns and the answer carries
  `X-Wooltimate-Endpoint` with the right address. Behind a proxy that rewrites the Host header this can be a false alarm.
- Claude Desktop reads its configuration only at start: after the connect / relay script, quit it completely (not
  just close the window) and start it again.

## Tools vanished or fewer than 8 gateways
- The plugin needs the **MCP Adapter plugin ≥ 0.7.2**. The connection check / admin notice says which state it is in:
  - **shadowed:** another plugin brings its own older adapter copy and loads it first, so the old copy runs. Updating
    the MCP Adapter plugin does not help – update or deactivate the plugin that bundles the old copy.
  - **too old, bundled:** only another plugin's old copy runs → install and activate the MCP Adapter plugin.
  - **too old from a mu-plugin / theme / custom code:** whoever set up the site updates or removes that copy.
  - **broken:** the adapter was installed from a source-code zip without its libraries → use the wordpress.org copy.
  - **missing / inactive:** install / activate it.
- `wooltimate-context` → `versions.mcp_adapter` shows the running version.
- Another plugin registering abilities under Wooltimate AI's names: those never run (`wooltimate_ability_hijacked`) –
  the admin deactivates that plugin.
- A plugin switched on or off changes the tool set and guides: `_meta.guides` differs → call `wooltimate-context` again.

## "Credential rejected" or a connection that drops on one call
- A firewall / security plugin in front of the endpoint (NinjaFirewall, Wordfence and similar) can block one request – often
  one carrying PHP code – and the client then shows it as a credential / auth error although the password is fine. Ask the
  admin to look at the firewall's log and allow the MCP endpoint; `wooltimate/friction-list` collects such cases. A
  `code_refused` from Wooltimate AI itself comes back as a normal refusal with a `hint`, not as an auth error.
