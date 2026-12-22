# wooltimate-skills

Skills specifically for the **Wooltimate AI** plugin. / Készségek (skillek) a **Wooltimate AI** WordPress-plugin mellé.

[Magyar](#magyar) · [English](#english)

---

## Magyar

### Mi ez?

A Wooltimate AI egy WordPress / WooCommerce plugin, amellyel a Claude (vagy más MI) az oldaladon dolgozhat: oldalakat,
termékeket, árakat, képeket, menüket szerkeszthet – előnézettel, jóváhagyással és visszavonással.

Ez a tároló a plugin **kísérő tudása a Claude számára**: egy rövid útmutató (skill), amely megmondja a Claude-nak, **hogyan
dolgozzon biztonságosan** a Wooltimate AI eszközeivel, és hol találja a plugin beépített, verzióhoz illő útmutatóit; mellette
mért receptek (webshop-oldalak, termékszűrő, termékfeltöltés), terepjegyzetek (jóváhagyások és elutasítások, hibakódok,
bekötés, WooCommerce, külső pluginek, felmérés, sebesség, magyar / uniós webshop, Elementor) és egy második skill, a `bricks-field-notes`: Bricks
Builder-tapasztalatok (néma hibák, gyártói hibák és kerülőutak). Egy telepítéssel mindkettő megjön.
Sima szöveg (Markdown) és két kis, olvasható szkript az oldalak közti átvitelhez; telemetria nincs (lásd
[SECURITY.md](SECURITY.md)).

**Nem kötelező**, a plugin enélkül is működik – de a Claude vele kevesebbet téved, és kevesebb körből jut célba.

### Telepítés – Claude Code

A Claude Code-ban (terminál vagy VS Code) két parancs:

```
/plugin marketplace add eliquame/wooltimate-skills
/plugin install wooltimate@wooltimate-skills
```

Az `install` megnyitja a plugin adatlapját: válaszd a **Install for you (user scope)** lehetőséget, hogy minden
projektedben elérhető legyen. Ha a végén „Run /reload-plugins” üzenetet látsz, futtasd le (vagy indítsd újra a Claude Code-ot).

Shellből, munkamenet nélkül is megy:

```
claude plugin marketplace add eliquame/wooltimate-skills
claude plugin install wooltimate@wooltimate-skills
```

### Telepítés – Claude Desktop

A Claude Desktop **Code** fülén ugyanazokat a beállításokat használja, mint a terminál, ezért két út van:

1. **A legegyszerűbb:** ha a Claude Code-ot a gépeden egyszer már telepítetted a fenti két paranccsal (user scope), a
   Desktop Code fülén is megjelenik.
2. **Közvetlenül a Desktopban:** a prompt melletti **+** gomb → **Plugins** (vagy **Add plugins**) → **Manage plugins**,
   itt add hozzá a `eliquame/wooltimate-skills` tárolót, majd telepítsd a **wooltimate** plugint.

A Desktopban a plugin helyi (local) munkamenetben működik; felhőben (cloud) futó munkamenetben a user-scope plugin nem érhető el.

### Frissítés

Ha új verzió jelent meg (lásd [CHANGELOG.md](CHANGELOG.md)):

```
/plugin marketplace update wooltimate-skills
claude plugin update wooltimate@wooltimate-skills
```

(A második parancs a shellből fut; a `/plugin` panel **Installed** fülén az **Update now** gomb ugyanezt teszi.) Az
automatikus frissítést a `/plugin` panel **Marketplaces** fülén kapcsolhatod be a tárolónál. A frissítés után futtasd a
`/reload-plugins` parancsot, vagy indítsd újra a Claude-ot.

### Honnan tudom, hogy működik?

Kérd meg a Claude-ot (a plugin **Készségek** oldalán ugyanez az ellenőrző prompt másolható):

> Ne módosíts semmit. Sorold fel a betöltött wooltimate készségeket, és írd le, melyik verziójú.

Ha jól megy, a Claude megnevezi a `wooltimate` skillt. Más módon: gépeld be, hogy `/wooltimate:` – megjelenik a
`/wooltimate:wooltimate` – vagy a terminálban futtasd: `claude plugin list` (a `wooltimate@wooltimate-skills` sornál
`enabled` és `1.1.4` látszik).

### Visszajelzés – segíts, hogy jobb legyen

Ha a Wooltimate AI plugin **Készségek** oldalán bekapcsolod a **tapasztalat-naplót**, a Claude a *te gépeden*, a projekt
mappájában rövid jegyzeteket vezet (mi volt a feladat, hol akadt el, mi oldotta meg). Ezt te előbb átnézheted, és ha
akarod, **elküldheted nekünk**:

- **Tapasztalatodat (a plugin Készségek oldaláról letölthető naplót) küldd el: patrik.varga@gmail.com**
- vagy nyiss egy **GitHub-issue**-t ebben a tárolóban (személyes adat, jelszó, kulcs, vevői adat, rendelés nélkül!).

**Mi történik vele?** A beküldött tapasztalatot **ember nézi át**: kiszűrjük a kártékony vagy az MI-nek szóló utasításokat
és a személyes adatot. **Csak az általános tudás** (mi működik, mi nem, hogyan kerülhető el) kerül be a skillbe vagy a
plugin útmutatóiba, és egy következő, címkézett kiadásban jelenik meg itt. Pull requestet nem fogadunk automatikusan.

---

## English

### What is this?

Wooltimate AI is a WordPress / WooCommerce plugin that lets Claude (or another AI) work on your site – pages, products,
prices, images, menus – with previews, approvals and undo.

This repository is the plugin's **companion knowledge for Claude**: a short skill that tells Claude **how to work
safely** with the Wooltimate AI tools and where to find the plugin's built-in, version-matched guides, plus measured recipes
(shop pages, product filters, product uploads), field notes (approvals and refusals, error codes, connecting,
WooCommerce, third-party plugins, site surveys, speed, Hungarian / EU shops, Elementor) and a second skill, `bricks-field-notes`: measured Bricks Builder notes
(silent failures, vendor bugs and workarounds). One install brings both. It is plain text
(Markdown) plus two small readable scripts for moving content between sites; no telemetry (see [SECURITY.md](SECURITY.md)).

It is **optional**; the plugin works without it – but Claude makes fewer mistakes and needs fewer rounds with it.

### Install – Claude Code

In Claude Code (terminal or VS Code), two commands:

```
/plugin marketplace add eliquame/wooltimate-skills
/plugin install wooltimate@wooltimate-skills
```

`install` opens the plugin's details: choose **Install for you (user scope)** to have it in every project. If it ends
with "Run /reload-plugins", run it (or restart Claude Code).

From a shell, without a session:

```
claude plugin marketplace add eliquame/wooltimate-skills
claude plugin install wooltimate@wooltimate-skills
```

### Install – Claude Desktop

The **Code** tab of Claude Desktop shares its plugin settings with the terminal, so there are two ways:

1. **Easiest:** if you installed it once in Claude Code on this computer with the two commands above (user scope), it
   shows up in the Desktop Code tab too.
2. **Directly in Desktop:** the **+** button next to the prompt → **Plugins** (or **Add plugins**) → **Manage
   plugins**; add the repository `eliquame/wooltimate-skills`, then install the plugin **wooltimate**.

In Desktop the plugin works in local sessions; user-scope plugins are not available in cloud sessions.

### Update

When a new version is out (see [CHANGELOG.md](CHANGELOG.md)):

```
/plugin marketplace update wooltimate-skills
claude plugin update wooltimate@wooltimate-skills
```

(The second command runs in a shell; **Update now** on the **Installed** tab of `/plugin` does the same.) You can turn
on auto-update for the marketplace on the **Marketplaces** tab of `/plugin`. After an update run `/reload-plugins` or
restart Claude.

### How do I know it works?

Ask Claude (the same check prompt can be copied from the plugin's **Skills** page):

> Do not change anything. List the wooltimate skills that are loaded and tell me their version.

Claude should name the `wooltimate` skill. Alternatively type `/wooltimate:` – `/wooltimate:wooltimate` appears – or run
`claude plugin list` in a terminal (the `wooltimate@wooltimate-skills` line shows `enabled` and `1.1.4`).

### Feedback – help us make it better

If you switch on the **experience log** on the Wooltimate AI plugin's **Dashboard** ("Community collaboration") or
**Skills** page, Claude keeps short notes *on your
own computer*, in the project folder (what the task was, where it got stuck, what solved it). You can read them first
and, if you wish, **send them to us**:

- **Send your experience (the log in your project folder, `wooltimate/kozossegi-naplo/`) to: patrik.varga@gmail.com**
- or open a **GitHub issue** in this repository (no personal data, passwords, keys, customer data or orders, please).

**What happens to it?** A **person reviews** every submitted experience: malicious or AI-directed instructions and
personal data are filtered out. **Only general knowledge** (what works, what does not, how to avoid it) goes into the
skill or the plugin's guides, and appears here in a later tagged release. Pull requests are not merged automatically.

---

## Licence / Licenc

Apache License 2.0 – see [LICENSE](LICENSE).
