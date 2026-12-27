# OpenTodo TaskNotes Bridge

[English](README.md) · [Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) · [AGPL-3.0](LICENSE)

Nutze deine Aufgaben unterwegs in [OpenTodo](https://github.com/OpenTodoApp/OpenTodo) und am Computer in [Obsidian](https://obsidian.md/) mit dem [TaskNotes-Plugin](https://tasknotes.dev/). Erstelle, bearbeite oder erledige eine Aufgabe in einer der beiden Apps: Die Bridge überträgt unterstützte Änderungen automatisch in die andere App.

Die Bridge läuft als eigener Docker-Container auf deinem Heimserver. Du verwendest weiterhin den normalen OpenTodo-Server und dessen Apps; dort musst du nichts Zusätzliches installieren.

```text
OpenTodo (Handy / Browser)  ⇄  Bridge (Docker)  ⇄  TaskNotes (.md-Dateien)
                                                     ↕
                                                  Obsidian
```

## So legst du los

Du brauchst Docker mit Compose, ein OpenTodo-Konto (oder einen neuen Server) und einen TaskNotes-Vault, auf den die Bridge zugreifen kann. Ein Raspberry Pi 4 mit einem 64-Bit-Betriebssystem eignet sich als Einstieg für das vorgesehene ARM64-Image.

**Wo liegen deine Obsidian-Dateien?**

| Deine Situation | Passender Einstieg |
|---|---|
| Vault in einem Ordner auf dem Docker-Host, z. B. auf einer SSD | [Lokaler Vault](deploy/tasknotes-bridge/README.de.md#4a-lokaler-vault) |
| Vault in Nextcloud oder einem anderen HTTPS-WebDAV-Dienst | [WebDAV-Vault](deploy/tasknotes-bridge/README.de.md#4b-webdav-vault) |
| Vault liegt nur auf deinem Laptop | [So machst du ihn erreichbar](deploy/tasknotes-bridge/README.de.md#1-vor-dem-start) |

**[Schritt-für-Schritt-Installation starten](deploy/tasknotes-bridge/README.de.md#quick-start)** — mit einer Testvorschau, bevor Änderungen vorgenommen werden. Nextcloud ist optional.

> Public Beta: Beginne mit einem Test-Vault und Testkonto und erstelle Sicherungen. Die Bridge synchronisiert in beide Richtungen und ist kein Backup. Auch bestätigte endgültige Löschungen können übertragen werden.

## Dokumentation

- [Installation, Beispiele und Fehlerbehebung](deploy/tasknotes-bridge/README.de.md)
- [Alle Umgebungsvariablen und Standardwerte](deploy/tasknotes-bridge/CONFIGURATION.de.md)
- [Unterstützte Aufgabeneigenschaften und Grenzen](deploy/tasknotes-bridge/README.de.md#was-wird-synchronisiert)
- [Updates und Wartung](deploy/tasknotes-bridge/README.de.md#updates-und-wartung)
- [Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) · [Problem melden](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/issues)

## Abgrenzung zu OpenTodo

Dies ist ein unabhängiges, inoffizielles Projekt. Es enthält die Bridge-Änderungen an einem festgelegten OpenTodo-CLI-Stand, keine eigene Distribution des Servers oder der Apps. Für deren Installation, Funktionen und Releases siehe das [Originalprojekt](https://github.com/OpenTodoApp/OpenTodo).

Die [Quellcode-Übersicht](SOURCE-LAYOUT.md) erklärt die Abgrenzung. Die ursprünglichen Lizenz- und Urheberrechtshinweise bleiben gültig. Vielen Dank an die OpenTodo-Mitwirkenden.
