# Installation und Alltag

[English](README.md) · [Projektstartseite](../../README.de.md) · [Alle Umgebungsvariablen](CONFIGURATION.de.md)

Diese Anleitung setzt voraus, dass du auf deinem Docker-Host ein Terminal öffnen und eine Compose-Datei bearbeiten kannst, aber noch nie eine Bridge eingerichtet hast. Die Beispiele beschreiben die Konfiguration der Beta 0.4.0. Verwende die Dateien aus demselben **veröffentlichten** [Release](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) wie dein Docker-Image. Eine Versionsnummer im Quellcode allein bedeutet noch nicht, dass das Image erschienen ist.

## Quick Start

### 1. Vor dem Start

- Ein Docker-Host, z. B. ein Raspberry Pi 4 mit 64-Bit-Linux, Docker und dem Compose-v2-Plugin. Prüfe das mit `uname -m` (`aarch64` auf einem 64-Bit-Pi) und `docker compose version`. Die Images werden für ARM64 und AMD64 gebaut, nicht für 32-Bit-ARM.
- Ein vorhandenes OpenTodo-Konto oder ein neuer OpenTodo-Server (die Compose-Datei kann ihn mitstarten).
- Obsidian mit installiertem und eingerichtetem TaskNotes-Plugin. Ein **Vault** ist der Ordner mit deinen Notizen, einschließlich des versteckten Einstellungsordners `.obsidian`. TaskNotes speichert jede Aufgabe als eigene Markdown-Datei (`.md`).
- Eine Kopie deines Vaults sowie ein separates Testkonto für den ersten Versuch. Für den Import vorhandener Notizen ist ein neues, leeres Konto am einfachsten: gleichnamige, noch nicht verknüpfte Aufgaben werden **nicht** automatisch zusammengeführt. Sichere deine echten Daten.

Entscheide, wie die Bridge auf deinen Test-Vault zugreifen soll:

- **Lokal (für den ersten Test empfohlen):** Kopiere den Vault (einschließlich `.obsidian`) auf den Pi, z. B. nach `/home/alex/Obsidian/TestVault` oder auf eine angeschlossene SSD. Ein Ordner auf deinem Laptop ist nicht automatisch für Docker auf dem Pi erreichbar. Die Testkopie ist unabhängig vom Original. Für den Alltag brauchst du zusätzlich eine Dateisynchronisation zwischen deinem Computer und dem Host oder nutzt WebDAV.
- **WebDAV:** Liegt dein Vault bereits in Nextcloud oder einem anderen HTTPS-WebDAV-Dienst, greift die Bridge direkt auf die Aufgabendateien zu. Obsidian muss ebenfalls mit diesen Dateien arbeiten, z. B. über den Nextcloud-Desktop-Sync-Client. Für den lokalen Betrieb brauchst du Nextcloud nicht.

Öffne den Vault in Obsidian und prüfe in den TaskNotes-Einstellungen den Aufgabenordner, die Einstellungsdatei des Plugins (normalerweise `.obsidian/plugins/tasknotes/data.json`) und, falls aktiviert, den Archivordner. Lege fehlende Ordner in Obsidian an. Erstelle eine einfache Testaufgabe, etwa **Milch kaufen**.

### 2. Docker-Dateien herunterladen

Öffne im gewünschten [Release](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) den Quellcode und lade aus `deploy/tasknotes-bridge/` diese Dateien herunter (über den Raw-/Download-Knopf von GitHub):

- [docker-compose.yml](docker-compose.yml) — legt die beiden Dienste und den dauerhaften Speicher fest.
- [docker-compose.local.yml](docker-compose.local.yml) — zusätzlich nötig, wenn du lokale Dateien verwendest.

Lege die Dateien in einen eigenen Ordner auf deinem Pi, z. B. `~/tasknotes-bridge`. Erstelle dort eine neue Datei namens `.env`:

```sh
cd ~/tasknotes-bridge
touch .env
chmod 600 .env
nano .env
```

Beginne mit diesen wenigen Einstellungen (für den Rest gibt es Standardwerte):

```dotenv
BRIDGE_REPLICAS=0
BRIDGE_TASKNOTES_DRY_RUN=true
BRIDGE_DELETE_PROTECTION=true
```

Die Bridge bleibt damit zunächst gestoppt, verwendet den Vorschaumodus und aktiviert den optionalen Schutz vor endgültigen Löschungen. Belasse für den ersten Test die Image-Version aus der mitgelieferten Compose-Datei. Die vollständige [.env.example](.env.example) ist eine Referenz; du musst sie nicht komplett ausfüllen. Ergänze die folgenden Zeilen in derselben `.env` ohne doppelte Einträge. Ersetze Beispielpfade, Adressen und Geheimnisse durch deine eigenen Werte. Setze Passwörter mit Dollarzeichen oder Leerzeichen in einfache Anführungszeichen.

### 3. OpenTodo verbinden

**OpenTodo läuft schon?** Trage dessen Basisadresse in deine `.env` ein, zum Beispiel:

```dotenv
OPENTODO_URL=https://todo.example.org
```

Die Adresse muss **aus dem Bridge-Container** erreichbar sein. `localhost` bzw. `127.0.0.1` bedeutet dort die Bridge selbst, nicht deinen Pi oder einen anderen Container. Ein vorhandener Server ist beispielsweise über eine vertrauenswürdige HTTPS-Adresse oder über seine private Netzwerkadresse und den freigegebenen Port erreichbar, wenn das so konfiguriert ist. Starte den optionalen mitgelieferten OpenTodo-Server nicht; die folgenden Befehle verwenden `--no-deps`, damit er nicht automatisch gestartet wird.

**Noch kein Server?** Nutze für einen ersten lokalen Test den mitgelieferten Dienst. Ergänze:

```dotenv
OPENTODO_URL=http://opentodo:8080
OPENTODO_BASE_URL=http://localhost:8082
OPENTODO_SETUP_TOKEN='HIER_DEIN_EIGENES_ZUFAELLIGES_GEHEIMNIS'
```

Erzeuge ein eigenes zufälliges Setup-Geheimnis aus mindestens 16 Zeichen, z. B. mit `openssl rand -hex 24`. Starte zunächst nur OpenTodo:

```sh
docker compose up -d opentodo
docker compose ps
```

Warte, bis der Dienst als gesund (healthy) angezeigt wird. Öffne [http://localhost:8082](http://localhost:8082) im Browser auf dem Docker-Host. Arbeitest du von deinem Computer aus, öffne dort ein Terminal und verwende folgenden SSH-Tunnel (ersetze `alex@192.168.1.50` durch deinen SSH-Benutzer und die IP des Pi). Lass die Verbindung offen:

```sh
ssh -L 8082:127.0.0.1:8082 -L 8083:127.0.0.1:8083 alex@192.168.1.50
```

Öffne dann dieselbe localhost-Adresse im Browser auf deinem Computer. Lege mit dem Setup-Geheimnis das erste Konto an. Für einen dauerhaften Familienserver mit Handy-Zugriff richte nach der [offiziellen OpenTodo-Docker-Anleitung](https://github.com/OpenTodoApp/OpenTodo/blob/main/docs/self-hosting/docker.md) eine vertrauenswürdige HTTPS-Adresse ein und lade Familienmitglieder ein. Leite die unverschlüsselten HTTP-Ports nicht im Router ins Internet weiter.

**Bei beiden Varianten:** Melde dich in dem Konto an, das du synchronisieren möchtest. Erstelle unter **Settings → Integrations → API tokens** (Einstellungen → Integrationen → API-Token) einen Token, z. B. namens `TaskNotes Bridge`, mit Zugriff **Full** (vollständig, nicht Read oder auf einen Workspace beschränkt). Kopiere den Wert in die `.env`:

```dotenv
OPENTODO_TOKEN='HIER_DEIN_API_TOKEN'
```

Der Token ist wie ein Passwort für die Bridge, nicht dein normales Anmeldepasswort. Halte ihn geheim und teile weder die `.env` noch Screenshots mit dem Token.

### 4a. Lokaler Vault

Ist dein Test-Vault auf dem Pi/Host gespeichert, ergänze diesen Block in der `.env`:

```dotenv
COMPOSE_FILE=docker-compose.yml:docker-compose.local.yml
BRIDGE_STORAGE=local
BRIDGE_VAULT_HOST_PATH=/home/alex/Obsidian/TestVault
BRIDGE_TASKS_PATH=TaskNotes/Tasks
BRIDGE_SETTINGS_PATH=.obsidian/plugins/tasknotes/data.json
BRIDGE_ARCHIVE_PATH=
BRIDGE_PUID=1000
BRIDGE_PGID=1000
```

`COMPOSE_FILE` sorgt unter Linux dafür, dass Compose beide heruntergeladenen Dateien lädt. Du brauchst dadurch bei den folgenden Befehlen keine zusätzlichen Parameter. Passe Host- und Aufgabenpfad deinem Vault an. Liegt der Aufgabenordner beispielsweise direkt als `Tasks` im Vault, verwende `BRIDGE_TASKS_PATH=Tasks`. Im Container ist der Vault unter `/vault` erreichbar; Aufgaben-, Einstellungs- und Archivpfade beziehen sich auf dessen Wurzel, nicht auf absolute Pfade auf dem Pi.

So sieht der Beispielordner auf dem Pi aus:

```text
/home/alex/Obsidian/TestVault/
├── .obsidian/plugins/tasknotes/data.json
└── TaskNotes/Tasks/
    └── Milch kaufen.md
```

Der Vault-Ordner selbst ist der Host-Pfad, `TaskNotes/Tasks` der relative Aufgabenpfad.

Führe `id -u` und `id -g` als Linux-Benutzer aus, dem die Dateien gehören bzw. der Zugriff darauf hat, und verwende diese Zahlen für PUID/PGID. Die Bridge muss die Einstellungen lesen und im Aufgaben- und Archivordner lesen und schreiben können. Sie ändert nicht die Dateieigentümer im Vault. Bei einer SSD prüfe, ob sie vor dem Start eingehängt ist. Verwende ein Linux-Dateisystem wie ext4, vermeide symbolische Links und starte nie mit einem instabilen Mount.

Wenn der Archivordner nicht richtig aus den TaskNotes-Einstellungen erkannt wird, trage bei `BRIDGE_ARCHIVE_PATH` den existierenden Ordner relativ zum Vault ein. Andernfalls lass den Wert leer.

**Weiter mit [Schritt 5](#5-vorschau-vor-dem-ersten-schreiben).** Ergänze nicht den WebDAV-Block.

### 4b. WebDAV-Vault

Überspringe diesen Abschnitt, wenn du lokale Dateien nutzt. WebDAV ist ein Standard, um über HTTPS auf Dateien zuzugreifen. Du musst Nextcloud nicht in Docker einhängen.

Lade den **gesamten Test-Vault** samt verstecktem Ordner `.obsidian` in deine Nextcloud hoch bzw. synchronisiere ihn dorthin. Die WebDAV-Adresse findest du in den Einstellungen der Dateien-App. Erstelle in den Sicherheitseinstellungen deines Nextcloud-Kontos ein eigenes App-Passwort für die Bridge.

Beispiel: Deine WebDAV-Basisadresse ist `https://cloud.example.org/remote.php/dav/files/alex/` und dein Vault liegt in `Obsidian/TestVault`. Ergänze dann:

```dotenv
BRIDGE_STORAGE=webdav
BRIDGE_WEBDAV_TASKS_URL=https://cloud.example.org/remote.php/dav/files/alex/Obsidian/TestVault/TaskNotes/Tasks/
BRIDGE_WEBDAV_SETTINGS_URL=https://cloud.example.org/remote.php/dav/files/alex/Obsidian/TestVault/.obsidian/plugins/tasknotes/data.json
BRIDGE_WEBDAV_ARCHIVE_URL=
BRIDGE_WEBDAV_USERNAME=alex
BRIDGE_WEBDAV_PASSWORD='HIER_DEIN_APP_PASSWORT'
```

Passe Server, Benutzer und Pfade an. Verwende deinen tatsächlichen WebDAV-Benutzernamen, nicht den Anzeigenamen. Leerzeichen in URLs werden als `%20` geschrieben. Die Aufgaben-URL zeigt auf einen Ordner, die Einstellungs-URL auf eine Datei; beide müssen existieren. Verwende die HTTPS-WebDAV-Adresse, nicht einen öffentlichen Freigabelink oder die normale Nextcloud-Browseradresse. Lass die Einstellungs-URL nur leer, wenn du bewusst die TaskNotes-Standardeinstellungen nutzen möchtest. Falls das Archiv nicht automatisch richtig erkannt wird, trage dessen genaue URL innerhalb desselben Vaults ein. Bei anderen WebDAV-Diensten gilt dasselbe Prinzip, aber die Basisadresse kann anders sein; bedingte Schreibzugriffe und MOVE müssen unterstützt werden. Verwende ein gültiges, vertrauenswürdiges TLS-Zertifikat.

### 5. Vorschau vor dem ersten Schreiben

Führe im Ordner mit deinen Compose-Dateien diese Befehle aus:

```sh
docker compose config --quiet
docker compose pull tasknotes-bridge
docker compose run --rm --no-deps tasknotes-bridge --dry-run
```

Ein **Dry-Run** (Testlauf) berechnet die geplanten Änderungen, ohne Aufgabenänderungen zu schreiben. Schlägt ein Befehl fehl oder enthält das Ergebnis unerwartete Änderungen, halte hier an und prüfe die [Fehlerbehebung](#fehlerbehebung). Bei einem neuen, leeren OpenTodo-Konto mit einer gültigen Testnotiz sollte die Vorschau eine neu anzulegende Aufgabe in OpenTodo zeigen. Es sollten keine unerwarteten Konflikte, Warnungen oder Löschungen auftauchen. Die Ausgabe kann private Aufgabeninhalte enthalten. Eine Vorschau ist keine Garantie für spätere Synchronisationen mit inzwischen geänderten Daten.

### 6. Automatische Synchronisation starten

Ändere erst nach erfolgreicher Vorschau diese beiden bestehenden Zeilen in der `.env`:

```dotenv
BRIDGE_REPLICAS=1
BRIDGE_TASKNOTES_DRY_RUN=false
```

Dann:

```sh
docker compose up -d --no-deps tasknotes-bridge
docker compose ps
docker compose logs -f tasknotes-bridge
```

Die Bridge prüft nun regelmäßig beide Seiten (standardmäßig 30 Sekunden nach jedem Durchlauf). Warte auf einen erfolgreichen Durchlauf. Mit Strg+C verlässt du die Log-Anzeige, der Container läuft weiter. Teste beide Richtungen: Erstelle eine Aufgabe in Obsidian und suche sie in OpenTodo. Ändere in OpenTodo ihren Titel oder erledige sie und prüfe die Änderung in Obsidian. Warte bei WebDAV auch auf die Dateisynchronisation mit deinem Computer. Wenn du das Verhalten verstanden hast, sichere deine echten Daten und richte einen separaten produktiven Betrieb mit eigenem Konto, Ordner und Bridge-Volume ein (siehe unten).

## Optionales Webinterface

Die Bridge besitzt eine eigene Administrationsseite, unabhängig von OpenTodo. Sie zeigt den letzten Sync, den Verbindungszustand, Aufgabentitel und Änderungen getrennt nach Richtung. Außerdem kannst du dort den Sync pausieren, einen Dry-Run anfordern und Verbindungen testen.

Ergänze in der `.env`:

```dotenv
BRIDGE_WEB_ENABLED=true
BRIDGE_WEB_PASSWORD='HIER_EIGENES_PASSWORT_MIT_MINDESTENS_16_ZEICHEN'
```

Entferne in der `docker-compose.yml` beim Dienst **tasknotes-bridge** die Kommentarzeichen des optionalen Port-Blocks (Einrückung beibehalten):

```yaml
    ports:
      - "${BRIDGE_WEB_BIND:-127.0.0.1}:${BRIDGE_WEB_PORT:-8083}:8081"
```

Übernimm die Änderung mit `docker compose up -d --no-deps tasknotes-bridge`. Öffne [http://localhost:8083](http://localhost:8083) auf dem Host (oder verwende den SSH-Tunnel aus Schritt 3). Benutzername: `admin`; Passwort: dein zuvor gewähltes Passwort. Belasse die lokale Bind-Adresse und verwende bei Fernzugriff einen vertrauenswürdigen HTTPS-Reverse-Proxy statt eines öffentlich erreichbaren HTTP-Ports. Der Verlauf enthält private Aufgaben. Nichtleere ENV-Werte haben Vorrang vor bearbeitbaren Web-Einstellungen; siehe [Referenz](CONFIGURATION.de.md).

## Fehlerbehebung

| Was du siehst | Das solltest du zuerst prüfen |
|---|---|
| Kein Bridge-Container | Hast du `BRIDGE_REPLICAS=1` gesetzt und `up -d` ausgeführt? Standardmäßig bleibt er absichtlich gestoppt. |
| Image not found / no matching manifest | Prüfe veröffentlichte Releases, den Image-Tag und die Betriebssystemarchitektur. Ein 32-Bit-Pi-OS wird nicht unterstützt. |
| Connection refused / Timeout | Läuft OpenTodo und ist `OPENTODO_URL` aus Docker erreichbar? Verwende nicht Container-localhost für einen anderen Server. |
| HTTP 401 / 403 | Prüfe den vollständigen API-Token bzw. WebDAV-Benutzer, App-Passwort und Berechtigungen. |
| HTTP 404 / Settings not found | Prüfe Ordner, Einstellungs-URL oder lokale relative Pfade. Vergiss den versteckten `.obsidian`-Ordner nicht. |
| Permission denied | Prüfe SSD-Mount, PUID/PGID und Ordnerrechte. Vergib nicht pauschal Schreibrechte für alle und betreibe die Bridge nicht als root. |
| Compatibility blocked / unhealthy | Prüfe `docker compose logs --tail=80 tasknotes-bridge`, Zugangsdaten und OpenTodo-Version. Lass die Kompatibilitätsprüfung aktiv. |
| File locked (423) / Konflikt / unerwartete Löschung | Pausiere oder stoppe die Bridge, prüfe die Aufgabe und Logs, behebe Zugriffsprobleme bzw. widersprüchliche Änderungen. Der State bleibt für erneute Versuche erhalten. Lösche ihn nicht und erzwinge keinen Sync. |

Um Änderungen zu stoppen, führe `docker compose stop tasknotes-bridge` aus (niemals `down -v`). Starte nach der Prüfung mit `docker compose up -d --no-deps tasknotes-bridge` erneut. Wenn du Hilfe benötigst, [melde ein Problem](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/issues) mit Bridge- und Serverversion, Speicherart und anonymisierten Logs. Entferne Token, Passwörter und persönliche Aufgabeninhalte.

## Updates und Wartung

- **Backup:** Sichere Vault, OpenTodo-Daten und das separate Docker-Volume der Bridge (im Container unter `/data`). Darin stehen unter anderem die Zuordnung der Aufgaben-IDs, der Fortschritt noch nicht abgeschlossener Schreibvorgänge (Journal) und der Verlauf. Stoppe die Bridge, bevor du das Volume kopierst. Lösche es nicht zur Fehlerbehebung.
- **Update:** Lies die [Release-Hinweise](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases), stoppe die Bridge und sichere zuerst deine Daten. Setze `BRIDGE_IMAGE` auf die neue veröffentlichte Version. Behalte vorhandene Volumes, Speicherart, Konto und Aufgabenordner bei. Mache vor dem Neustart einen Dry-Run wie in Schritt 5. Die Bridge bietet feste Tags und mitwandernde Tags wie `0.4` und `latest` für aktuelle reguläre Releases. Eine feste Version erleichtert die Wiederherstellung; ein Pull allein erneuert keinen laufenden Container.
- **Familien:** Die Bridge nutzt die Berechtigungen des konfigurierten OpenTodo-Kontos sowie die gewählten Vault-Ordner. Sie ist keine Mehrbenutzerverwaltung; private Aufgaben sind nicht zwangsläufig privat, wenn du deinen Vault teilst. Betreibe niemals zwei Bridges gegen dasselbe Konto/denselben Ordner. Nutze für eine separate Instanz ein eigenes Konto, einen eigenen Ordner, ein eigenes Compose-Projekt und ein anderes `BRIDGE_DATA_VOLUME` (ggf. auch einen anderen Admin-Port).
- **Vom Test-Vault zu echten Daten oder von lokal zu WebDAV wechseln:** Stoppe die alte Instanz. Verwende getrennten, neuen Bridge-State für die andere Identität. Überschreibe oder verwirf keine noch offenen Journale. Prüfe einen neuen Dry-Run vor dem Freigeben von Schreibzugriffen.

### Update von 0.3.x auf 0.4.0

**Konfigurationsänderung:** Es werden nur noch die Namen mit `BRIDGE_`- bzw. `OPENTODO_`-Präfix unterstützt. Stoppe die Bridge und sichere Vault, OpenTodo und Bridge-Volume. Verwende die neuen Compose-Dateien. Prüfe deine bisherige `.env` anhand der [Konfigurationsreferenz](CONFIGURATION.de.md), z. B. `PUID` → `BRIDGE_PUID`, `WEBDAV_TASKS_URL` → `BRIDGE_WEBDAV_TASKS_URL`, `OT_COMPATIBILITY_MODE` → `BRIDGE_COMPATIBILITY_MODE`, `TZ` → `BRIDGE_TZ` bzw. `OPENTODO_TZ`. Falls du `warn` verwendet hast, wähle `auto` oder `strict`. Eine fehlgeschlagene Kompatibilitätsprüfung blockiert immer den Sync.

Die alte Dockhand-Compose-Datei entfällt; nutze `docker-compose.yml` (bei lokalem Vault zusätzlich `docker-compose.local.yml`). Übernimm deine bisherigen Zugangsdaten und Volume-Namen, **nicht** die komplette Beispieldatei. Prüfe die Sicherheits- und Löschoptionen ausdrücklich und führe vor dem Neustart einen Dry-Run aus. Gespeicherte Web-Einstellungen, Aufgaben-Zuordnungen und Journale bleiben unverändert.

## Konfiguration

Du musst nicht alle Umgebungsvariablen setzen. In der [vollständigen Konfigurationsreferenz](CONFIGURATION.de.md) findest du Standardwerte, optionale Einstellungen und Hinweise zum Update. Die Benachrichtigungsdienste Gotify und ntfy sind optional; die Bridge funktioniert auch ohne sie. Mit `BRIDGE_OBSIDIAN_VAULT_NAME` kannst du Links nutzen, die deinen Vault in Obsidian öffnen.

## Was wird synchronisiert

| Bereich | Verhalten |
|---|---|
| Titel, Beschreibung, Erledigt, Priorität | Beide Richtungen; bestehende Dateinamen und eigene YAML-Felder bleiben erhalten. Zusätzliche Prioritätsstufen werden auf OpenTodos Stufen 1–4 abgebildet. |
| Geplant und fällig | Geplant entspricht dem Kalender/Do-on-Datum, fällig der Deadline. Datum bzw. minutengenaue Uhrzeit; nicht unterstützte Zeitformate bleiben erhalten. |
| Status, Tags, Kontexte | Nativer Erledigt-Status und Labels mit reservierten Präfixen `status/`, `context/`, `project/`, `tag/`. |
| Projekte, Unteraufgaben, Abhängigkeiten | Ein natives Projekt und eindeutige übergeordnete Aufgabe; weitere Projekte als Labels; einfache Ende-zu-Anfang-Abhängigkeiten. |
| Erinnerungen, Zeiterfassung, Wiederholung | Nur unterstützte native Formen. Nicht unterstützte Strukturen und komplexe Wiederholungsregeln bleiben auf ihrer Ursprungsseite. |
| Archiv | Bei eingerichtetem Archiv entspricht das Verschieben einer verknüpften Notiz ins Archiv dem Papierkorb in OpenTodo; auch Wiederherstellungen werden übertragen. Ohne eingerichtetes Archiv pausieren entsprechend markierte Aufgaben den Sync. |
| Wikilinks | `BRIDGE_OBSIDIAN_VAULT_NAME` auf den exakten Vault-Namen des Geräts setzen und `obsidian:open` in OpenTodos App-Link-Einstellungen erlauben. Einfache Links und native URL-Anhänge werden abgebildet. |
| Kalender | Die native Kalender-/CalDAV-Funktion in OpenTodo bleibt unverändert. Das Löschen eines Kalendereintrags entfernt die Terminierung, nicht die Aufgabe. |

Die Bridge synchronisiert keine beliebigen Obsidian-Notizen und keine binären Anhänge. Eigene YAML-Felder, komplexe Referenzen und nicht unterstützte Eigenschaften bleiben auf ihrer Ursprungsseite erhalten. Die Bridge verarbeitet unverschlüsselte Markdown-Dateien und ersetzt keine verschlüsselte Vault-Synchronisation.

### Archivieren, wiederherstellen und löschen

Richte in TaskNotes einen vorhandenen Archivordner ein (das Verschieben archivierter Aufgaben aktivieren) oder setze den Archivpfad bzw. die URL ausdrücklich. Archiviere eine verknüpfte Testaufgabe und stelle sie in der anderen App wieder her, bevor du echte Daten nutzt.

- Archivieren ist umkehrbar: In OpenTodo wandert die Aufgabe in den Papierkorb; in TaskNotes wandert die Datei in das Archiv.
- Bestätigte endgültige Löschungen werden in beide Richtungen übertragen. Das Leeren des Papierkorbs in OpenTodo kann unveränderte verknüpfte Markdown-Dateien entfernen; das Löschen einer zuvor verknüpften Archivdatei kann die entsprechende Aufgabe im OpenTodo-Papierkorb endgültig löschen.
- Verschwundene aktive Dateien werden anders behandelt; standardmäßig blockiert sie die separate Grenze für unbestätigte Entfernungen. Gleichzeitige Bearbeitungen, Wiederherstellungen oder unvollständige Bestandsprüfungen blockieren unsichere endgültige Änderungen.
- Der optionale Schutz vor endgültigen Löschungen ist **standardmäßig ausgeschaltet**. Der Schnellstart schaltet ihn bewusst ein: Mit aktiviertem Schutz gelten standardmäßig höchstens 50 Aufgaben und 50 % der zuvor verknüpften Aufgaben pro Durchlauf. Für Archivierungen gelten eigene Grenzen. Löschschutz und Vorschau ersetzen kein Backup.

### Weiterführender Betrieb

Die Bridge prüft die Kompatibilität und bewahrt bei Fehlern ihren State auf. Lass die automatische Kompatibilitätsprüfung aktiv. Gleichzeitige Dateibearbeitungen können zu Konflikten führen; bei lokalen Dateien können konkurrierende Schreibvorgänge anderer Programme nicht vollständig ausgeschlossen werden. Ungültige verknüpfte Notizen können isoliert werden, während unbetroffene Aufgaben weiter synchronisiert werden. WebDAV-Sperren werden mit erneuten Versuchen bearbeitet. Unabgeschlossene Schreibvorgänge müssen vor dem nächsten Durchlauf abgeschlossen werden. Bewahre bei der Wiederherstellung `/data/bridge/pending.json` und die dazugehörigen Fortschritts- und State-Dateien auf. Es gibt keine atomare Transaktion über beide Systeme hinweg.

Gotify und ntfy sind standardmäßig deaktiviert. Konfiguriere eine geschützte Server-URL und Token (bei ntfy zusätzlich das Topic) anhand der [Referenz](CONFIGURATION.de.md). Ab INFO und ausführlicher werden Titel endgültig gelöschter Aufgaben auch bei deaktivierten allgemeinen Titelmeldungen übertragen. Fehler beim Nachrichtenversand unterbrechen den Sync nicht. Der private Webverlauf speichert standardmäßig Aufgabentitel und unterstützte Feldänderungen.

## Release-Historie

- **0.4.0:** ausschließlich kanonische ENV-Namen, Entfernen der redundanten Alt-Compose-Datei und des einmaligen Migrations-Workflows, keine Umgehung der Kompatibilitätsprüfung.

- **0.3.1:** Eigenständige Projektdokumentation, zweisprachiger Einstieg für Docker-Einsteiger und klare Abgrenzung zum OpenTodo-Originalprojekt.

- **0.3.0:** Richtungsstatistiken, endgültige Löschung in beide Richtungen, optionaler Löschschutz, deutsche ENV-Referenz und Docker-Tags `0.3` / `latest`.
- **0.2.2:** lokaler Vault, übersichtliche ENV-Namen, generische Compose- und Dokumentationsstruktur.
- **0.2.0–0.2.1:** Webinterface, Verlauf, Gotify/ntfy und Log-Level.
- **0.1.x:** Eigenschaftsmapping, Archivierung, ETag-/Lock-Wiederaufnahme, Kompatibilitätsprüfung und Quarantäne.

[Releases und Docker-Images](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases)
