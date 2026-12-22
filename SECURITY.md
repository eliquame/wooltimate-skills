# Security / Biztonság

## What this repository is / Mi ez a tároló

**EN.** This repository contains **Markdown text, two small JSON descriptors** (`.claude-plugin/plugin.json`,
`.claude-plugin/marketplace.json`) **and two small transfer scripts** (see below). It is the knowledge Claude reads before it works with the Wooltimate AI plugin.

- The **only executable files** are `skills/wooltimate/scripts/transfer.sh` and `transfer.ps1` (the same job for
  macOS / Linux and Windows). There is no other script, no PHP, JavaScript or Python file, no hook, no MCP server, no
  installer.
- **What the two scripts do:** they move a content package (products, pages) from one of your sites to another through
  your computer. They run only when that transfer is started, never by themselves; they call only the two site
  addresses in the one-time tickets you give them, ask for no password, never print the ticket, and delete a ticket
  file after reading it. The downloaded package stays in your temporary folder until you delete it.
- There is **no telemetry**: nothing in it sends data anywhere.
- **No code is downloaded.** Apart from the content package above, the skill fetches nothing from the internet; updates
  reach you only through the plugin update in Claude (by hand, or automatically if you turned that on).
- Only **reviewed knowledge** is added. Only the maintainers write to the repository, and every change is read by a
  person first. **Pull requests are not merged automatically** (and are generally not accepted); suggestions are
  welcome as issues or by e-mail.

**HU.** A tároló **Markdown szöveget, két kis JSON-leírót és két kis átviteli szkriptet** tartalmaz (lásd lent). Ez az a tudás, amit a Claude
elolvas, mielőtt a Wooltimate AI pluginnal dolgozik.

- **Futtatható fájl csak kettő van:** `skills/wooltimate/scripts/transfer.sh` és `transfer.ps1` (ugyanaz a feladat
  macOS / Linux, illetve Windows alatt). Más szkript, PHP-, JavaScript- vagy Python-fájl, hook, MCP-szerver, telepítő
  nincs benne.
- **Mit csinál a két szkript:** egy tartalomcsomagot (termékek, oldalak) visz át az egyik oldaladról a másikra, a
  gépeden keresztül. Csak akkor fut, ha ezt az átvitelt elindítják, magától soha; csak a megadott egyszeri jegyekben
  lévő két oldalcímet hívja, jelszót nem kér, a jegyet nem írja ki, a jegyfájlt beolvasás után törli. A letöltött csomag
  az ideiglenes mappádban marad, amíg nem törlöd.
- **Nincs telemetria:** semmi nem küld adatot sehova.
- **Kódot nem tölt le:** a fenti tartalomcsomagon kívül a skill semmit nem húz le az internetről; frissítés csak a
  Claude plugin-frissítésével érkezik (kézzel, vagy önműködően, ha ezt bekapcsoltad).
- A tárolóba **csak átnézett tudás** kerül. Csak a karbantartók írnak bele, minden változtatást előbb ember olvas át.
  **Pull requestet nem fogadunk automatikusan**; javaslatot issue-ban vagy e-mailben várunk.

## Experience reports / Tapasztalat-naplók

**EN.** If you choose to send us an experience log (the notes the skill can keep on your own computer, switchable on
the plugin's *Skills* page), a **person reviews it before anything from it is used**: we look for malicious or
AI-directed instructions and for personal or sensitive data, which are removed. Only **general knowledge** (what
worked, what failed, how to avoid it) may go into the skill. Please do not send passwords, keys, customer data, orders
or page content.

**HU.** Ha elküldöd a tapasztalat-naplót (a jegyzetek, amelyeket a skill a te gépeden vezethet; a plugin *Készségek*
oldalán kapcsolható), **ember nézi át, mielőtt bármit felhasználnánk belőle:** kiszűrjük a kártékony vagy az MI-nek
szóló utasításokat és a személyes / érzékeny adatot. Csak **általános tudás** (mi sikerült, mi nem, hogyan kerülhető
el) kerülhet a skillbe. Kérjük, ne küldj jelszót, kulcsot, vevői adatot, rendelést vagy oldaltartalmat.

## Reporting a problem or abuse / Hiba vagy visszaélés bejelentése

**EN.** If you find a mistake in the skill text, text that could mislead Claude or cause harm, or any abuse of this
repository, write to **patrik.varga@gmail.com** (or open a GitHub issue for non-sensitive matters). Please do not put
secrets or personal data into an issue.

**HU.** Ha hibát találsz a skill szövegében, olyan szöveget, ami félrevezetheti a Claude-ot vagy kárt okozhat, vagy
visszaélést tapasztalsz a tárolóval, írj a **patrik.varga@gmail.com** címre (nem érzékeny ügyben GitHub issue is jó).
Titkot vagy személyes adatot ne írj issue-ba.

## Trust note / Megbízhatóság

You can read every file before installing: everything, the two scripts included, is plain text. / Telepítés előtt minden fájl
elolvasható: a két szkript is sima szöveg.
