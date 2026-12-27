# Installation and everyday use

[Deutsch](README.de.md) · [Project home](../../README.md) · [All environment variables](CONFIGURATION.md)

This guide assumes you know how to open a terminal on your Docker host and edit a Compose file, but have not used a bridge before. The examples describe the 0.4.0 beta configuration. Use the files from the same **published** [release](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases) as your image; a version in the source tree is not necessarily published yet.

## Quick start

### 1. Before you start

- A Docker host such as a Raspberry Pi 4 running a 64-bit Linux OS, with Docker and the Compose v2 plugin. Check with `uname -m` (`aarch64` on a 64-bit Pi) and `docker compose version`. Images are built for ARM64 and AMD64, not 32-bit ARM.
- An existing OpenTodo account or a new OpenTodo server (the Compose file can start one).
- Obsidian with TaskNotes installed and configured. A **vault** is the folder containing your notes, including the hidden `.obsidian` settings folder. In TaskNotes specifically, each task is a Markdown file (`.md`).
- A copy of your vault and a disposable OpenTodo account for your first test. Prefer a new, empty account for importing existing notes: unrelated tasks with the same title will **not** be merged automatically. Keep real data backed up.

Choose how the bridge should access the test vault:

- **Local (recommended for the first test):** copy the vault (including `.obsidian`) onto the Pi, e.g. to `/home/alex/Obsidian/TestVault` or an attached SSD. A folder on your laptop is *not* automatically accessible to Docker on the Pi. This test copy is independent of your original. For regular use, arrange separate file synchronization between your computer and the host, or use WebDAV.
- **WebDAV:** if your vault is already stored on Nextcloud or another HTTPS WebDAV service, the bridge can read and write the task files there directly. Obsidian must also use the same files, e.g. via the Nextcloud desktop sync client. Installing Nextcloud is not required for local mode.

Open the vault in Obsidian and check the TaskNotes settings: the task folder, the plugin's settings file (normally `.obsidian/plugins/tasknotes/data.json`) and, if enabled, the archive folder. Create any missing folders through Obsidian. Use a simple test task such as **Buy milk**.

### 2. Get the Docker files

From your chosen [release](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases), open the source tree and download these files from `deploy/tasknotes-bridge/` (use GitHub's Raw/download button):

- [docker-compose.yml](docker-compose.yml) — configures both services and persistent storage.
- [docker-compose.local.yml](docker-compose.local.yml) — also needed for local files.

Put them in a dedicated directory on the Pi, e.g. `~/tasknotes-bridge`. In that directory create a new `.env` file:

```sh
cd ~/tasknotes-bridge
touch .env
chmod 600 .env
nano .env
```

Start with these few settings (the rest have defaults):

```dotenv
BRIDGE_REPLICAS=0
BRIDGE_TASKNOTES_DRY_RUN=true
BRIDGE_DELETE_PROTECTION=true
```

This keeps the bridge stopped until you explicitly start it, requests preview mode and enables the optional permanent-deletion guard. Leave the image version in the supplied Compose file unchanged for your first test. The complete [.env.example](.env.example) is a reference, not a file you need to fill out. Add the lines in the following steps to the same `.env`, without duplicate keys. Replace example paths, addresses and secrets with your own; single-quote passwords if they contain dollar signs or spaces.

### 3. Connect OpenTodo

**Already have OpenTodo?** Add its base address to `.env`, for example:

```dotenv
OPENTODO_URL=https://todo.example.org
```

It must be reachable **from the bridge container**. `localhost` or `127.0.0.1` inside the bridge means the bridge itself, not the Pi or another container. An existing service may be reachable through a trusted HTTPS address, or through its private network address and published port if configured for that. Do not start the optional included OpenTodo service; the commands below use `--no-deps` to avoid starting it.

**Don't have a server yet?** Use the included service for an initial local test. Add:

```dotenv
OPENTODO_URL=http://opentodo:8080
OPENTODO_BASE_URL=http://localhost:8082
OPENTODO_SETUP_TOKEN='REPLACE_WITH_YOUR_OWN_RANDOM_SECRET'
```

Generate your own random setup secret of at least 16 characters, e.g. with `openssl rand -hex 24`. Start only OpenTodo:

```sh
docker compose up -d opentodo
docker compose ps
```

Wait until it is healthy. Open [http://localhost:8082](http://localhost:8082) in a browser on the Docker host. If you're working remotely, run this from your computer (replace `alex@192.168.1.50` with your Pi's SSH login and address) and keep the tunnel open:

```sh
ssh -L 8082:127.0.0.1:8082 -L 8083:127.0.0.1:8083 alex@192.168.1.50
```

Then open the same localhost address on your computer. Create the owner account using your setup secret. For a permanent family installation and phone access, follow the [official OpenTodo Docker guide](https://github.com/OpenTodoApp/OpenTodo/blob/main/docs/self-hosting/docker.md) to configure a trusted HTTPS address and invite family members. Do not forward the plain HTTP ports on your router.

**Both setups:** sign in to the account you want to synchronize. In **Settings → Integrations → API tokens**, create a token named e.g. `TaskNotes Bridge`, with **Full** access (not Read or workspace-restricted). Copy the value into `.env`:

```dotenv
OPENTODO_TOKEN='REPLACE_WITH_YOUR_API_TOKEN'
```

A token is a password for the bridge, not your normal login password. Keep it private; do not share `.env` or screenshots containing it.

### 4a. Local vault

If your test vault is on the Pi/host, add this block to `.env`:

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

`COMPOSE_FILE` tells Compose on Linux to load both downloaded files, so the subsequent commands need no extra flags. Change the host path and task path to match your vault. If your task folder is `Tasks` directly inside the vault, use `BRIDGE_TASKS_PATH=Tasks`. The bridge sees the vault at `/vault`; the task, settings and archive paths are relative to its root, not absolute paths on the Pi.

Here is the example folder on the Pi:

```text
/home/alex/Obsidian/TestVault/
├── .obsidian/plugins/tasknotes/data.json
└── TaskNotes/Tasks/
    └── Buy milk.md
```

The vault directory itself is the host path; `TaskNotes/Tasks` is the relative task path.

Run `id -u` and `id -g` as the Linux user that owns or has access to the vault, and use those numbers for PUID/PGID. The bridge needs to read settings and read/write the task and archive folders. It does not change the vault's file ownership. On an SSD, verify the disk is mounted before starting; use a Linux filesystem such as ext4, avoid symlinks, and never run against an unstable mount.

Set `BRIDGE_ARCHIVE_PATH` to an existing folder relative to the vault if automatic detection from TaskNotes settings is not correct. Otherwise leave it empty.

**Continue at [step 5](#5-preview-before-writing).** Do not add the WebDAV block.

### 4b. WebDAV vault

Skip this section if you chose local storage. WebDAV is a standard way to access files over HTTPS. You do not need to mount Nextcloud inside Docker.

In Nextcloud, upload/sync the **whole test vault**, including the hidden `.obsidian` folder. In the Files app find your WebDAV address (file settings); in your account's Security settings create a separate app password for the bridge.

For example, if the WebDAV base address is `https://cloud.example.org/remote.php/dav/files/alex/` and your vault folder is `Obsidian/TestVault`, add:

```dotenv
BRIDGE_STORAGE=webdav
BRIDGE_WEBDAV_TASKS_URL=https://cloud.example.org/remote.php/dav/files/alex/Obsidian/TestVault/TaskNotes/Tasks/
BRIDGE_WEBDAV_SETTINGS_URL=https://cloud.example.org/remote.php/dav/files/alex/Obsidian/TestVault/.obsidian/plugins/tasknotes/data.json
BRIDGE_WEBDAV_ARCHIVE_URL=
BRIDGE_WEBDAV_USERNAME=alex
BRIDGE_WEBDAV_PASSWORD='REPLACE_WITH_YOUR_APP_PASSWORD'
```

Replace the server, user and paths. Use your actual WebDAV username, not your display name. Spaces in URLs must be written as `%20`. The tasks URL points to a folder, the settings URL to a file; both must exist. Use the HTTPS DAV URL, not a public share link or the normal Nextcloud browser URL. Leave the settings URL blank only if intentionally using TaskNotes defaults. Set an explicit archive URL inside the same vault if automatic detection is not correct. Other WebDAV servers follow the same principle but may have a different base URL; conditional writes and MOVE must be supported. Use a valid, trusted TLS certificate.

### 5. Preview before writing

In the directory with your Compose files, run:

```sh
docker compose config --quiet
docker compose pull tasknotes-bridge
docker compose run --rm --no-deps tasknotes-bridge --dry-run
```

A **dry-run** calculates planned changes without publishing task writes. If a command fails or the result contains unexpected changes, stop here and check [troubleshooting](#troubleshooting). On a new empty OpenTodo account with one valid test note, expect one task to be created in OpenTodo. The report should show no unexpected conflicts, warnings or deletions. Output may contain private task information. Dry-run is not a guarantee of how future, changed data will sync.

### 6. Start automatic sync

Only after a successful preview, change these two existing lines in `.env`:

```dotenv
BRIDGE_REPLICAS=1
BRIDGE_TASKNOTES_DRY_RUN=false
```

Then:

```sh
docker compose up -d --no-deps tasknotes-bridge
docker compose ps
docker compose logs -f tasknotes-bridge
```

The bridge now checks both sides after each cycle (30 seconds by default). Wait for a successful cycle. Press Ctrl+C to leave the logs; the container keeps running. Test both directions: create a task in Obsidian, look for it in OpenTodo; change its title or completion in OpenTodo and look for the change in Obsidian. With WebDAV, allow time for your desktop file sync too. Once you understand the behavior, back up your real data and set up a separate production instance with its own account/folder/bridge volume (see below).

## Optional web interface

The bridge has its own administration page, separate from OpenTodo. It shows the last sync, connection health, task titles and changes in each direction, and lets you pause sync, request a dry-run and test connections.

Add to `.env`:

```dotenv
BRIDGE_WEB_ENABLED=true
BRIDGE_WEB_PASSWORD='REPLACE_WITH_A_UNIQUE_PASSWORD_AT_LEAST_16_CHARACTERS'
```

In `docker-compose.yml`, under **tasknotes-bridge**, remove the comment markers from the optional port mapping (keep its indentation):

```yaml
    ports:
      - "${BRIDGE_WEB_BIND:-127.0.0.1}:${BRIDGE_WEB_PORT:-8083}:8081"
```

Apply with `docker compose up -d --no-deps tasknotes-bridge`. Open [http://localhost:8083](http://localhost:8083) on the host (or use the SSH tunnel above). Username: `admin`; password: the one you chose. Leave the default loopback binding; use a trusted HTTPS reverse proxy for remote access, not an exposed HTTP port. The history contains private tasks. Non-empty ENV values take priority over editable UI settings; see the [reference](CONFIGURATION.md).

## Troubleshooting

| What you see | First thing to check |
|---|---|
| No bridge container | Did you set `BRIDGE_REPLICAS=1` and run `up -d`? The default is stopped on purpose. |
| Image not found / no matching manifest | Check published releases, the tag in Compose and your OS architecture. A 32-bit Pi OS is not supported. |
| Connection refused / timeout | Is OpenTodo running, and is `OPENTODO_URL` reachable from Docker? Never use container localhost for a remote server. |
| HTTP 401 / 403 | Check the full API token or WebDAV app password, username and permissions. |
| HTTP 404 / settings not found | Check the folder and settings URL or the local relative paths. Include the hidden `.obsidian` folder. |
| Permission denied | Check the SSD mount, PUID/PGID and directory permissions. Do not grant everyone write access or run the bridge as root. |
| Compatibility blocked / unhealthy | Check `docker compose logs --tail=80 tasknotes-bridge`, credentials and the OpenTodo version. Leave compatibility checks enabled. |
| File locked (423) / conflict / unexpected deletion | Pause or stop the bridge, inspect the task and logs; fix access or conflicting edits. State is retained for retries. Do not delete the state or force the sync. |

To stop changes immediately, run `docker compose stop tasknotes-bridge` (never `down -v`). To restart after checking, use `docker compose up -d --no-deps tasknotes-bridge`. For help, [open an issue](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/issues) with your bridge and server versions, storage type and anonymized logs; remove tokens, passwords and personal task content.

## Updates and maintenance

- **Backup:** keep the original vault, OpenTodo data and the bridge's separate Docker volume (mounted as `/data`) backed up. The latter holds the link between task IDs, progress of unfinished writes and history. Stop the bridge before copying its volume. Do not delete it to fix a problem.
- **Update:** review [release notes](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases), stop the bridge and back up first. Set `BRIDGE_IMAGE` to the new published version, keep the same existing volumes, backend, account and task folder. Run a dry-run as in step 5 before starting again. The bridge supports fixed tags and floating tags such as `0.4` and `latest` for current regular releases. A fixed version makes recovery easier; pulling a floating tag alone does not recreate a container.
- **Families:** the bridge uses the rights of its configured OpenTodo account and chosen vault folders. It is not a multi-user account manager; don't assume that private tasks remain private if the vault is shared. Never run two bridges against the same account/folder. For a separate instance use a different account, folder, Compose project and `BRIDGE_DATA_VOLUME` (and different admin port if enabled).
- **Changing from a test to a real vault or from local to WebDAV:** stop the old instance and use fresh, separate bridge state for the different identity. Do not overwrite or discard a pending journal. Review a new dry-run before allowing writes.

### Upgrade from 0.3.x to 0.4.0

**Breaking configuration change:** only names prefixed with `BRIDGE_` or `OPENTODO_` are supported. Stop the bridge and back up your vault, OpenTodo and bridge volume. Use the new Compose files. Check your existing `.env` against the [environment reference](CONFIGURATION.md), e.g. `PUID` → `BRIDGE_PUID`, `WEBDAV_TASKS_URL` → `BRIDGE_WEBDAV_TASKS_URL`, `OT_COMPATIBILITY_MODE` → `BRIDGE_COMPATIBILITY_MODE`, `TZ` → `BRIDGE_TZ` and/or `OPENTODO_TZ`. If you used `warn`, select `auto` or `strict` instead. A failed compatibility check always blocks sync.

The old Dockhand Compose file is gone; use `docker-compose.yml` (plus `docker-compose.local.yml` for local vaults). Keep your existing credentials and volume names, **not** the entire example file. Review safety and deletion settings explicitly and run a dry-run before restarting. Saved web settings, task identities and pending journals stay unchanged.

## Configuration

You do not need to set all environment variables. The [complete environment reference](CONFIGURATION.md) lists defaults, optional settings and upgrade details. Gotify and ntfy notifications are optional; the bridge works without either. You can also use `BRIDGE_OBSIDIAN_VAULT_NAME` for links that open your vault in Obsidian.

## What is synchronized

| Area | Behavior |
|---|---|
| Title, description, completion, priority | Bidirectional; existing filenames and custom YAML retained. Extra priority levels map to OpenTodo's 1–4. |
| Scheduled / due | Scheduled maps to calendar/do-on; due maps to deadline. Date/minute precision; unsupported time formats are preserved. |
| Status, tags, contexts | Native completion and labels; reserved prefixes `status/`, `context/`, `project/`, `tag/`. |
| Projects, subtasks, dependencies | One native project and one unambiguous parent; secondary projects as labels; simple finish-to-start blockers. |
| Reminders, time tracking, recurrence | Supported native forms only; unsupported shapes and complex/repeating rules retained on their original side. |
| Archive | With configured archive, moving a linked note corresponds to native trash/restore. Without archive configuration, archive-tagged tasks pause sync. Explicit OpenTodo purge tombstones delete unchanged linked notes. Deleting a previously linked archived Markdown file purges the corresponding trashed task; simultaneous edits/restores are blocked. |
| Wikilinks | Set `BRIDGE_OBSIDIAN_VAULT_NAME` to the exact device vault name and allow `obsidian:open` in OpenTodo's app-link settings. Simple links and native URL attachments map; no binary transfers or arbitrary vault-note writes. |
| Calendar | Native OpenTodo/CalDAV integration remains unchanged. Removing a calendar event undates the task, not deletes it. |

Unsupported custom fields, unknown YAML, binary attachments and complex references are not flattened into lossy mappings. No binary upload/download; native-only fields stay in OpenTodo. The bridge handles plaintext Markdown (not a secure encrypted-vault sync). Test your plugin settings, permissions and installed server version before using production data.

### Archive, restore and delete

Configure an existing archive folder in TaskNotes (enable moving archived tasks) or explicitly set the archive path/URL. Archive a linked task and restore it from the other app to test before using real tasks.

- Archiving is reversible: in OpenTodo the task moves to Trash; in TaskNotes the file moves to the archive.
- Confirmed permanent deletion is synchronized in both directions. Emptying Trash in OpenTodo can remove unchanged linked Markdown files; deleting a previously linked archived file can permanently remove its corresponding trashed task in OpenTodo.
- Missing active files are treated differently; by default the unverified-removal limit blocks them. Conflicting edits, restores or incomplete inventories block unsafe permanent changes.
- The optional permanent-deletion protection is **off by default**. The quick start deliberately enables it: by default with protection enabled, the bridge caps permanent deletions at 50 tasks and 50% of previously linked tasks per cycle. Archive caps are separate. Protection and a preview do not replace backups.

### Advanced operation

The bridge checks compatibility and retains its state on a failure; leave automatic compatibility checking enabled. Concurrent file edits may cause conflicts; local files do not provide an atomic compare-and-swap against unrelated writers. Invalid tracked notes can be isolated while unaffected tasks continue. WebDAV locks are retried; unfinished writes must complete before the next cycle. Preserve `/data/bridge/pending.json` and associated progress/state when recovering. There is no distributed transaction across both systems.

Gotify and ntfy are disabled by default. Configure a protected server URL and token (plus ntfy topic) in the [reference](CONFIGURATION.md). At INFO or higher verbosity the titles of permanently deleted tasks are included even if general title reporting is disabled. Delivery failures do not interrupt sync. The private web history records titles and supported field changes by default.

## Release notes

- **0.4.0:** canonical environment names only, remove the duplicate deployment file and one-time migration workflow, fail-closed compatibility checks.

- **0.3.1:** Dedicated project documentation, bilingual beginner-friendly installation guidance, and explicit separation from upstream OpenTodo.

- **0.3.0:** directional sync reports, permanent deletion in both directions, optional deletion protection, German configuration reference and floating release tags.
- **0.2.2:** local vault backend, canonical environment names with backwards compatibility, generic Compose examples, shorter documentation.
- **0.2.0–0.2.1:** optional web administration, history, Gotify/ntfy and adjustable observability.
- **0.1.x:** TaskNotes property mapping, reversible archives, privilege drop, ETag/lock recovery, compatibility checks and quarantine.

Full history and published images: [GitHub Releases](https://github.com/asraelvudogel/OpenTodo-TaskNotes-Bridge/releases). Releases are tested by CI; the workflow publishes versioned amd64/arm64 images and the `0.4` / `latest` aliases for current regular releases only after checks succeed.
