# OpenTodo TaskNotes Bridge

[Deutsch](README.de.md) · [Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) · [AGPL-3.0](LICENSE)

Use your tasks in [OpenTodo](https://github.com/OpenTodoApp/OpenTodo) on your phone and in [Obsidian](https://obsidian.md/) with the [TaskNotes plugin](https://tasknotes.dev/) on your computer. Create, edit or complete a task in either app: the bridge transfers supported changes to the other app automatically.

The bridge runs as a separate Docker container on your home server. You keep using the normal OpenTodo server and apps; nothing needs to be installed in them.

```text
OpenTodo (phone / browser)  ⇄  Bridge (Docker)  ⇄  TaskNotes (.md files)
                                                     ↕
                                                  Obsidian
```

## Get started

You need Docker with Compose, an OpenTodo account (or a new server), and a TaskNotes vault that the bridge can access. A Raspberry Pi 4 with a 64-bit OS is a suitable starting point for the ARM64 image built by the release workflow.

**Where are your Obsidian files?**

| Your setup | Start here |
|---|---|
| Vault in a folder on your Docker host, e.g. an attached SSD | [Local vault](deploy/tasknotes-bridge/README.md#4a-local-vault) |
| Vault on Nextcloud or another HTTPS WebDAV server | [WebDAV vault](deploy/tasknotes-bridge/README.md#4b-webdav-vault) |
| Vault only on your laptop, not on the server | [How to make it accessible](deploy/tasknotes-bridge/README.md#1-before-you-start) |

**[Start the step-by-step installation](deploy/tasknotes-bridge/README.md#quick-start)** — including a safe preview before anything is changed. Nextcloud is optional.

> Public beta: use a test vault and test account first, and make backups. This is a two-way sync, not a backup tool. Confirmed permanent deletions can also be transferred.

## Documentation

- [Installation, examples and troubleshooting](deploy/tasknotes-bridge/README.md)
- [All environment variables and defaults](deploy/tasknotes-bridge/CONFIGURATION.md)
- [Supported task properties and limitations](deploy/tasknotes-bridge/README.md#what-is-synchronized)
- [Updates and maintenance](deploy/tasknotes-bridge/README.md#updates-and-maintenance)
- [Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) · [Report a problem](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/issues)

## Relationship to OpenTodo

This is an independent, unofficial project. It contains the bridge changes to a pinned OpenTodo CLI, not a separate distribution of the OpenTodo server or apps. For OpenTodo installation, features and releases, see the [original project](https://github.com/OpenTodoApp/OpenTodo).

See [SOURCE-LAYOUT.md](SOURCE-LAYOUT.md) for the source boundary. Upstream copyright and license notices remain applicable. Thanks to the OpenTodo contributors.
