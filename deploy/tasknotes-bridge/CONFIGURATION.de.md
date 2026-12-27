# Konfigurationsreferenz · 0.4.0

[Schnellstart](README.de.md#quick-start) · [English](CONFIGURATION.md)

**Neu hier?** Beginne mit der [Schritt-für-Schritt-Anleitung](README.de.md#quick-start), nicht mit dieser Liste. Die meisten Einstellungen sind optional und müssen nicht in deiner `.env` stehen.

## Wie funktioniert die .env?

Die Datei `.env` liegt neben deiner Compose-Datei. Schreibe pro Zeile eine Einstellung in der Form `NAME=Wert`. Ändere einen bestehenden Eintrag statt ihn zu duplizieren. Ein nicht gesetzter oder leerer Wert verwendet normalerweise den Standard aus der Tabelle (bzw. gespeicherte Web-Einstellungen bei bearbeitbaren Optionen). Werte in der Compose-Datei müssen an den Container weitergereicht werden. Nichtleere ENV-Einstellungen haben bei bearbeitbaren Sync-, Benachrichtigungs- und Verlaufseinstellungen Vorrang vor gespeicherten Web-Einstellungen.

| Was möchtest du tun? | Wichtige Einstellung |
|---|---|
| OpenTodo verbinden | `OPENTODO_URL`, `OPENTODO_TOKEN` |
| Lokalen Vault einbinden | `BRIDGE_STORAGE=local`, Host-Pfad und Aufgabenordner; lokale Compose-Ergänzung |
| WebDAV nutzen | `BRIDGE_WEBDAV_TASKS_URL`, Einstellungs-URL und Zugangsdaten |
| Erst gefahrlos testen | `BRIDGE_REPLICAS=0`, `BRIDGE_TASKNOTES_DRY_RUN=true`; siehe Schnellstart |
| Automatisch synchronisieren | `BRIDGE_REPLICAS=1`, `BRIDGE_TASKNOTES_DRY_RUN=false` |
| Löschungen begrenzen | `BRIDGE_DELETE_PROTECTION=true`; empfohlen für erste Tests, Produktstandard ist aus |
| Webinterface verwenden | `BRIDGE_WEB_ENABLED=true`, Passwort und Portfreigabe |

Nach Änderungen an der laufenden Bridge übernimm die ENV mit `docker compose up -d --no-deps tasknotes-bridge`. Bei Problemen oder unerwarteten Änderungen zuerst stoppen und eine Vorschau durchführen.

## Alle Einstellungen

Für lokalen Speicher unter Linux lädt `COMPOSE_FILE=docker-compose.yml:docker-compose.local.yml` beide Dateien. Das ist eine Docker-Compose-Einstellung, keine Bridge-Variable.

`OPENTODO_` bezeichnet OpenTodo-Einstellungen, `BRIDGE_` die Bridge. Manche Variablen gelten nur für das mitgelieferte Compose-Setup, nicht unmittelbar im Container. Pfade zu Geheimnissen sind **Containerpfade**; die Dateien nur lesbar mounten und der Bridge-UID/GID Leserechte geben. Die `.env` privat halten.

Verwende ausschließlich die unten aufgeführten Namen. Variablen ohne BRIDGE_- oder OPENTODO_-Präfix werden von der Bridge nicht gelesen. Lass bearbeitbare Variablen leer oder ungesetzt, um die Web-Einstellungen zu nutzen. Der OpenTodo-Server besitzt weitere, nicht von der Bridge verwaltete Optionen.

## OpenTodo (vollständigen API-Token in den Einstellungen erstellen)

| Variable | Standard | Beschreibung |
|---|---|---|
| `OPENTODO_IMAGE` | `ghcr.io/opentodoapp/opentodo:1.25.2` | Image des mitgelieferten Servers (nur Compose). |
| `OPENTODO_EXPECTED_VERSION` | leer | Optionale exakte Vorgabe der Serverversion; leer = automatische Kompatibilitätsprüfung. |
| `OPENTODO_DATA_VOLUME` | `tasknotes-bridge_opentodo-data` | Name des vorhandenen Server-Datenvolumes (nur Compose). |
| `OPENTODO_BASE_URL` | leer | Öffentliche Server-URL; bei Neuinstallation setzen. |
| `OPENTODO_SETUP_TOKEN` | leer | Zufälliger initialer Setup-Token (mind. 16 Zeichen); schützt die Ersteinrichtung eines neuen Servers. Im Schnellstart empfohlen. |
| `OPENTODO_BIND` | `127.0.0.1` | Host-Bind-Adresse des mitgelieferten Servers. |
| `OPENTODO_PORT` | `8082` | Host-Port des mitgelieferten Servers (Container: 8080). |
| `OPENTODO_WEBHOOKS_ALLOW_PRIVATE` | `false` | Private Webhook-/Kalenderziele auf dem mitgelieferten Server erlauben; Risiken vorher prüfen. |
| `OPENTODO_TOKEN` | leer | Vollständiger API-Token des Kontos; für die Bridge erforderlich. |
| `OPENTODO_TZ` | `Europe/Berlin` | Zeitzone des mitgelieferten Servers. |
| `OPENTODO_URL` | `http://opentodo:8080` | Aus dem Bridge-Container erreichbare OpenTodo-Adresse; Standard für den mitgelieferten Server. |

## Container und Speicher

| Variable | Standard | Beschreibung |
|---|---|---|
| `BRIDGE_IMAGE` | `ghcr.io/asraelvudogel/opentodo-tasknotes-bridge:0.4.0` | Bridge-Image-Tag (nur Compose); alternativ latest oder 0.4. |
| `BRIDGE_REPLICAS` | `0` | 0 = gestoppt, 1 = aktiv; niemals mehr als 1 (nur Compose). |
| `BRIDGE_PUID` | `1000` | Numerische Benutzer-ID ohne Root-Rechte; benötigt Speicherzugriff. |
| `BRIDGE_PGID` | `1000` | Numerische Gruppen-ID ohne Root-Rechte; benötigt Speicherzugriff. |
| `BRIDGE_DATA_VOLUME` | `tasknotes-bridge_bridge-data` | Name des vorhandenen separaten Bridge-State-Volumes (nur Compose). |
| `BRIDGE_TZ` | `Europe/Berlin` | Zeitzone der Bridge (IANA-Name). |
| `BRIDGE_STORAGE` | `webdav` | webdav oder local; Wechsel erfordert separaten State. |
| `BRIDGE_VAULT_HOST_PATH` | leer | Vorhandener Vault auf dem Docker-Host; für lokale Compose-Ergänzung erforderlich. |
| `BRIDGE_VAULT_PATH` | `/vault` | Absoluter Vault-Pfad im Container (lokale Ergänzung mountet /vault). |
| `BRIDGE_TASKS_PATH` | `TaskNotes/Tasks` | Vorhandener Aufgabenordner relativ zum lokalen Vault. |
| `BRIDGE_SETTINGS_PATH` | `.obsidian/plugins/tasknotes/data.json` | Vorhandene TaskNotes-Einstellungs-JSON relativ zum lokalen Vault. |
| `BRIDGE_ARCHIVE_PATH` | leer | Vorhandener Archivordner relativ zum Vault; leer = aus Einstellungen ermitteln. |

## WebDAV (HTTPS, vorhandene Ordner; optionale Einstellungs-URL)

| Variable | Standard | Beschreibung |
|---|---|---|
| `BRIDGE_WEBDAV_TASKS_URL` | leer | HTTPS-URL des vorhandenen Aufgabenordners; im WebDAV-Modus erforderlich. |
| `BRIDGE_WEBDAV_SETTINGS_URL` | leer | HTTPS-URL der Einstellungs-JSON; leer = TaskNotes-Standardeinstellungen. |
| `BRIDGE_WEBDAV_ARCHIVE_URL` | leer | HTTPS-Archivordner; leer = aus Einstellungen ermitteln. |
| `BRIDGE_WEBDAV_USERNAME` | leer | WebDAV-Benutzername; im WebDAV-Modus erforderlich. |
| `BRIDGE_WEBDAV_PASSWORD` | leer | WebDAV-Passwort; erforderlich, wenn keine Passwortdatei gesetzt ist. |
| `BRIDGE_WEBDAV_PASSWORD_FILE` | leer | Pfad zur gemounteten Passwortdatei im Container; hat Vorrang vor Passwort. |

## Synchronisation und Sicherheit

| Variable | Standard | Beschreibung |
|---|---|---|
| `BRIDGE_COMPATIBILITY_MODE` | `auto` | auto = CLI-/API-Vertrag prüfen; strict = zusätzlich exakten CLI-Fingerabdruck und Serverversion bzw. Versionsvorgabe verlangen. Fehlgeschlagene Prüfungen blockieren immer den Sync. |
| `BRIDGE_COMPATIBILITY_RECHECK_SECONDS` | `3600` | Erneute Prüfung unveränderter Kompatibilitätsidentität; mindestens 60 s. |
| `BRIDGE_OBSIDIAN_VAULT_NAME` | leer | Exakter Vault-Name auf dem Gerät für Obsidian-Links. |
| `BRIDGE_TASKNOTES_IMPORT_ORPHANS` | `false` | Ausdrücklicher einmaliger Import verwaister IDs, nur mit neuem State und leerem Ziel. |
| `BRIDGE_TASKNOTES_DRY_RUN` | `true` | true = nur Vorschau; false = echte Synchronisation. |
| `BRIDGE_TASKNOTES_MAX_DELETES` | `0` | Obergrenze für unbestätigt verschwundene aktive Notizen; 0 blockiert diese, nicht aber bestätigte endgültige Löschungen. |
| `BRIDGE_DELETE_PROTECTION` | `false` | Optionaler Schutz vor bestätigten endgültigen Löschungen in beiden Richtungen. |
| `BRIDGE_DELETE_MAX_COUNT` | `50` | Maximale Anzahl endgültiger Löschungen pro Durchlauf bei aktiviertem Schutz. |
| `BRIDGE_DELETE_MAX_PERCENT` | `50` | Maximaler Anteil zuvor verknüpfter Aufgaben (aktiv und archiviert) pro Durchlauf bei aktiviertem Schutz. |
| `BRIDGE_SYNC_INTERVAL_SECONDS` | `30` | Wartezeit nach jedem Durchlauf; 5–86400 s. |
| `BRIDGE_HEALTH_MAX_AGE_SECONDS` | `900` | Maximale Sekunden seit dem letzten erfolgreichen Durchlauf. |
| `BRIDGE_ARCHIVE_WARN_COUNT` | `10` | Warnung ab dieser Anzahl an Archivierungen. |
| `BRIDGE_ARCHIVE_WARN_PERCENT` | `20` | Warnung ab diesem Anteil an Archivierungen (mindestens 10 aktive Aufgaben). |
| `BRIDGE_ARCHIVE_MAX_COUNT` | `100` | Maximale Anzahl reversibler Archivierungen pro Durchlauf. |
| `BRIDGE_ARCHIVE_MAX_PERCENT` | `80` | Maximaler Anteil reversibler Archivierungen (mindestens 10 aktive Aufgaben). |
| `BRIDGE_LOG_LEVEL` | `INFO` | Docker-Log-Level: ERROR, WARNING, INFO, DEBUG, TRACE. |
| `BRIDGE_LOG_INCLUDE_TASK_TITLES` | `false` | Aufgabentitel in Docker-Logs aufnehmen. |
| `BRIDGE_LOG_INCLUDE_FIELD_CHANGES` | `false` | Unterstützte Feldänderungen in Docker-Logs aufnehmen. |

## Optional: Gotify oder ntfy

| Variable | Standard | Beschreibung |
|---|---|---|
| `BRIDGE_GOTIFY_URL` | leer | Server-Basis-URL, keine Nachrichten-/Topic-URL; leer = deaktiviert. |
| `BRIDGE_GOTIFY_TOKEN` | leer | Anwendungs-/Zugriffstoken; geschützten Endpunkt verwenden. |
| `BRIDGE_GOTIFY_TOKEN_FILE` | leer | Gemountete Token-Datei im Container; hat Vorrang vor Token. |
| `BRIDGE_GOTIFY_ERROR_AFTER` | `3` | Meldung nach so vielen vorübergehenden Fehlversuchen; kritische Vorfälle sofort. |
| `BRIDGE_GOTIFY_REMINDER_SECONDS` | `3600` | Ungelöste Vorfälle nach so vielen Sekunden erneut melden; 0 = aus. |
| `BRIDGE_NTFY_URL` | leer | Server-Basis-URL, keine Nachrichten-/Topic-URL; leer = deaktiviert. |
| `BRIDGE_NTFY_TOPIC` | leer | Privater Topic-Name; bei gesetzter ntfy-URL erforderlich. |
| `BRIDGE_NTFY_TOKEN` | leer | Anwendungs-/Zugriffstoken; geschützten Endpunkt verwenden. |
| `BRIDGE_NTFY_TOKEN_FILE` | leer | Gemountete Token-Datei im Container; hat Vorrang vor Token. |
| `BRIDGE_NTFY_ERROR_AFTER` | `3` | Meldung nach so vielen vorübergehenden Fehlversuchen; kritische Vorfälle sofort. |
| `BRIDGE_NTFY_REMINDER_SECONDS` | `3600` | Ungelöste Vorfälle nach so vielen Sekunden erneut melden; 0 = aus. |
| `BRIDGE_NTFY_LOG_LEVEL` | `WARNING` | Benachrichtigungsstufe: ERROR, WARNING, INFO, DEBUG, TRACE. |
| `BRIDGE_NTFY_NOTIFY_UNCHANGED` | `false` | Durchläufe ohne Änderungen melden, sofern die Stufe dies zulässt. |
| `BRIDGE_NTFY_INCLUDE_TASK_TITLES` | `false` | Aufgabentitel aufnehmen (Datenschutzoption). |
| `BRIDGE_NTFY_INCLUDE_FIELD_CHANGES` | `false` | Begrenzte unterstützte Feldänderungen aufnehmen (Datenschutzoption). |
| `BRIDGE_GOTIFY_LOG_LEVEL` | `WARNING` | Benachrichtigungsstufe: ERROR, WARNING, INFO, DEBUG, TRACE. |
| `BRIDGE_GOTIFY_NOTIFY_UNCHANGED` | `false` | Durchläufe ohne Änderungen melden, sofern die Stufe dies zulässt. |
| `BRIDGE_GOTIFY_INCLUDE_TASK_TITLES` | `false` | Aufgabentitel aufnehmen (Datenschutzoption). |
| `BRIDGE_GOTIFY_INCLUDE_FIELD_CHANGES` | `false` | Begrenzte unterstützte Feldänderungen aufnehmen (Datenschutzoption). |

## Optional: Webadministration

| Variable | Standard | Beschreibung |
|---|---|---|
| `BRIDGE_WEB_ENABLED` | `false` | Authentifiziertes Administrations-Webinterface aktivieren. |
| `BRIDGE_WEB_BIND` | `127.0.0.1` | Host-Bind-Adresse für optionale Portfreigabe (nur Compose). |
| `BRIDGE_WEB_PORT` | `8083` | Host-Port (nur Compose; Containerstandard 8081). |
| `BRIDGE_WEB_USERNAME` | `admin` | Administrator-Benutzername. |
| `BRIDGE_WEB_PASSWORD` | leer | Administrator-Passwort (mind. 16 Zeichen, wenn aktiviert). |
| `BRIDGE_WEB_PASSWORD_FILE` | leer | Gemountete Passwortdatei im Container; hat Vorrang vor Passwort. |
| `BRIDGE_HISTORY_RETENTION_DAYS` | `30` | Aufbewahrung des privaten Verlaufs, 1–365 Tage. |
| `BRIDGE_HISTORY_INCLUDE_TASK_TITLES` | `true` | Aufgabentitel im privaten Verlauf speichern. |
| `BRIDGE_HISTORY_INCLUDE_FIELD_CHANGES` | `true` | Unterstützte Feldänderungen im Verlauf speichern. |
| `BRIDGE_WEB_LISTEN` | `:8081` | Interner Admin-Listener (Port-Mapping erwartet 8081). |

### Feste und interne Werte

Der mitgelieferte Server verwendet `OPENTODO_ALLOW_SIGNUP=false`. Das Image setzt `OPENTODO_CONFIG=/data/config.json`; unverändert lassen. Upstream-Optionen wie `OPENTODO_PROFILE` und `OPENTODO_READ_ONLY` sind für den Stack nicht erforderlich. Read-only ist mit der Bridge nicht kompatibel; stattdessen Dry-Run verwenden. `BRIDGE_ADMIN_DATA_DIR` ist ein interner Testparameter (Standard `/data/bridge`), keine unterstützte Deployment-Einstellung. `TZ` bleibt die interne Betriebssystem-Zeitzone.

Bestätigte endgültige Löschungen werden standardmäßig synchronisiert. Die optionale Löschschutzgrenze gilt nur bei aktiviertem Schutz. Archivgrenzen und die Grenze für unbestätigte Entfernungen sind davon unabhängig. Archiv-Prozentgrenzen gelten ab 10 aktiven Aufgaben. Eine Löschung im zuvor verknüpften Archiv erfordert ein vollständiges Inventar beider Ordner und erneute Prüfung der fehlenden Datei. OpenTodo-Purges erfordern eine explizite Sync-Löschmarkierung. Gleichzeitige Wiederherstellungen, bearbeitete Notizen, ungültige Identitäten oder fehlerhafte Inventare blockieren irreversible Änderungen. OpenTodo löscht dabei nativ zugehörige Daten und gelöschte Unteraufgaben; die Bridge verweigert den Vorgang bei bekannten gelöschten Unteraufgaben, die nicht zur Löschung vorgesehen sind.

Gotify/ntfy melden ab INFO (oder ausführlicher) die Titel endgültig gelöschter Aufgaben, auch wenn allgemeine Titelmeldungen deaktiviert sind. Private Ziele verwenden. Der authentifizierte lokale Verlauf speichert standardmäßig Aufgabentitel und unterstützte Feldänderungen; explizite kanonische ENV- und gespeicherte Einstellungen bleiben gültig.

Beachte beim Wechsel von 0.3.x die [Update-Anleitung](README.de.md#updates-und-wartung). Vorhandene Volume-Mounts, Aufgaben-IDs, ausstehende Journale und gespeicherte Web-Einstellungen bleiben erhalten. Ersetze deine bestehende .env nicht durch die Beispieldatei.
