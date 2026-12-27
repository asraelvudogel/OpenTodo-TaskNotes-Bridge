# OpenTodo TaskNotes Bridge

[Deutsch](README.de.md) · [Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) · [AGPL-3.0](LICENSE)

An independent, unofficial Docker bridge for bidirectional synchronization between [OpenTodo](https://github.com/OpenTodoApp/OpenTodo) and [TaskNotes](https://tasknotes.dev/) Markdown tasks in Obsidian. The official OpenTodo server and apps remain unchanged.

## Features

- Local vault or HTTPS WebDAV
- Task properties, projects, labels and supported relationships
- Archive, restore and confirmed permanent deletion
- Dry-run, persistent sync state and compatibility checks
- Web administration, directional sync history, Gotify and ntfy

## Getting started

Use the [Quick Start and installation guide](deploy/tasknotes-bridge/README.md#quick-start). Start with a backup and dry-run.

- [Compose](deploy/tasknotes-bridge/docker-compose.yml) · [Local vault override](deploy/tasknotes-bridge/docker-compose.local.yml) · [Environment example](deploy/tasknotes-bridge/.env.example)
- [Configuration (English)](deploy/tasknotes-bridge/CONFIGURATION.md) · [Konfiguration (Deutsch)](deploy/tasknotes-bridge/CONFIGURATION.de.md)
- [Bridge changelog](deploy/tasknotes-bridge/README.md#release-notes) · [CI](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/actions/workflows/tasknotes-bridge-release.yml)

## Relationship to OpenTodo

This standalone repository contains the bridge changes to a pinned upstream CLI. It is not the official OpenTodo distribution. For upstream documentation and releases visit [OpenTodoApp/OpenTodo](https://github.com/OpenTodoApp/OpenTodo).

See [SOURCE-LAYOUT.md](SOURCE-LAYOUT.md) for the source boundary. Upstream copyright and license notices remain applicable. Thanks to the OpenTodo contributors.
