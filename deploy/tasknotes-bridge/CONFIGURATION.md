# Environment reference · 0.3.1

[Quick start](README.md#quick-start) · [Deutsch](CONFIGURATION.de.md)

**New here?** Start with the [step-by-step guide](README.md#quick-start), not this list. Most settings are optional and do not need to be written in your `.env`.

## How does .env work?

The `.env` file sits next to your Compose file. Write one setting per line as `NAME=value`. Change an existing entry instead of adding a duplicate. An unset or empty value normally uses the default below (or saved web settings for editable options). Compose must pass a variable into the container. Non-empty ENV values take precedence over saved web settings for editable sync, notification and history options.

| What do you want to do? | Key setting |
|---|---|
| Connect OpenTodo | `OPENTODO_URL`, `OPENTODO_TOKEN` |
| Connect a local vault | `BRIDGE_STORAGE=local`, host path and task folder; local Compose override |
| Use WebDAV | `BRIDGE_WEBDAV_TASKS_URL`, settings URL and credentials |
| Preview safely first | `BRIDGE_REPLICAS=0`, `BRIDGE_TASKNOTES_DRY_RUN=true`; see quick start |
| Sync automatically | `BRIDGE_REPLICAS=1`, `BRIDGE_TASKNOTES_DRY_RUN=false` |
| Limit deletions | `BRIDGE_DELETE_PROTECTION=true`; recommended for initial tests, product default is off |
| Open web administration | `BRIDGE_WEB_ENABLED=true`, password and port mapping |

After editing ENV for the running bridge, apply it using `docker compose up -d --no-deps tasknotes-bridge`. If you see unexpected changes or errors, stop it and preview before resuming.

## All settings

For local storage on Linux, `COMPOSE_FILE=docker-compose.yml:docker-compose.local.yml` is a Docker Compose setting (not a bridge setting) that loads both files.

`OPENTODO_` identifies OpenTodo settings and `BRIDGE_` identifies bridge settings. Some variables are used by the supplied Compose stack only, not inside the container. Paths to secret files are **container paths**: mount files read-only, with permissions for the bridge UID/GID. Keep `.env` private.

Legacy names (last column) are accepted for 0.3.x; a non-empty new name takes precedence. Remove both names or leave them empty to use an editable UI setting. The included OpenTodo server has additional upstream options not managed by the bridge.

## OpenTodo (create full API token in Settings)

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `OPENTODO_IMAGE` | `ghcr.io/opentodoapp/opentodo:1.25.2` | Image for the included server (Compose only). | — |
| `OPENTODO_EXPECTED_VERSION` | empty | Optional exact server version pin; empty = automatic compatibility. | — |
| `OPENTODO_DATA_VOLUME` | `tasknotes-bridge_opentodo-data` | Existing server data volume name (Compose only). | — |
| `OPENTODO_BASE_URL` | empty | Public server URL; set for a new server. | — |
| `OPENTODO_SETUP_TOKEN` | empty | Random initial setup token (16+ characters); protects initial account setup; recommended in the quick start. | — |
| `OPENTODO_BIND` | `127.0.0.1` | Host bind address of included server. | — |
| `OPENTODO_PORT` | `8082` | Host port of included server (container 8080). | — |
| `OPENTODO_WEBHOOKS_ALLOW_PRIVATE` | `false` | Allow private webhook/calendar targets on included server; review risks first. | — |
| `OPENTODO_TOKEN` | empty | Full account API token; required for bridge. | — |
| `OPENTODO_TZ` | `Europe/Berlin` | Timezone for included server. | `TZ` |
| `OPENTODO_URL` | `http://opentodo:8080` | OpenTodo address reachable from the bridge; shown default is for included server. | — |

## Container and storage

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `BRIDGE_IMAGE` | `ghcr.io/asraelvudogel/opentodo-tasknotes-bridge:0.3.1` | Bridge image tag (Compose only). | — |
| `BRIDGE_REPLICAS` | `0` | 0 = stopped, 1 = enabled; never use >1 (Compose only). | — |
| `BRIDGE_PUID` | `1000` | Non-root runtime numeric UID; must have storage access. | `PUID` |
| `BRIDGE_PGID` | `1000` | Non-root runtime numeric GID; must have storage access. | `PGID` |
| `BRIDGE_DATA_VOLUME` | `tasknotes-bridge_bridge-data` | Existing dedicated bridge state volume name (Compose only). | — |
| `BRIDGE_TZ` | `Europe/Berlin` | Bridge timezone (IANA name). | `TZ` |
| `BRIDGE_STORAGE` | `webdav` | webdav or local; switching requires separate state. | — |
| `BRIDGE_VAULT_HOST_PATH` | empty | Existing vault directory on Docker host; required by local Compose override. | — |
| `BRIDGE_VAULT_PATH` | `/vault` | Absolute vault directory inside container (local override mounts /vault). | — |
| `BRIDGE_TASKS_PATH` | `TaskNotes/Tasks` | Existing task folder relative to local vault. | — |
| `BRIDGE_SETTINGS_PATH` | `.obsidian/plugins/tasknotes/data.json` | Existing TaskNotes settings JSON relative to local vault. | — |
| `BRIDGE_ARCHIVE_PATH` | empty | Existing archive folder relative to local vault; empty = discover from settings. | — |

## WebDAV (HTTPS existing folders; optional settings URL)

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `BRIDGE_WEBDAV_TASKS_URL` | empty | HTTPS URL of existing task folder; required in webdav mode. | `WEBDAV_TASKS_URL` |
| `BRIDGE_WEBDAV_SETTINGS_URL` | empty | HTTPS settings JSON URL; empty = TaskNotes defaults. | `WEBDAV_SETTINGS_URL` |
| `BRIDGE_WEBDAV_ARCHIVE_URL` | empty | HTTPS archive collection; empty = discover from settings. | `WEBDAV_ARCHIVE_URL` |
| `BRIDGE_WEBDAV_USERNAME` | empty | WebDAV username; required in webdav mode. | `WEBDAV_USERNAME` |
| `BRIDGE_WEBDAV_PASSWORD` | empty | WebDAV password; required unless password file is set. | `WEBDAV_PASSWORD` |
| `BRIDGE_WEBDAV_PASSWORD_FILE` | empty | Path inside container to mounted password file; overrides password. | `WEBDAV_PASSWORD_FILE` |

## Sync and safety

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `BRIDGE_COMPATIBILITY_MODE` | `auto` | auto = probe; strict = exact built CLI/version or pin; warn = explicit opt-out from probe rejection, not pin checks. | `OT_COMPATIBILITY_MODE` |
| `BRIDGE_COMPATIBILITY_RECHECK_SECONDS` | `3600` | Recheck unchanged compatibility identity; minimum 60 s. | `OT_COMPATIBILITY_RECHECK_SECONDS` |
| `BRIDGE_OBSIDIAN_VAULT_NAME` | empty | Exact device vault name for Obsidian links. | `OBSIDIAN_VAULT_NAME` |
| `BRIDGE_TASKNOTES_IMPORT_ORPHANS` | `false` | Explicit one-time orphan ID import: new state and empty destination only. | `TASKNOTES_IMPORT_ORPHANS` |
| `BRIDGE_TASKNOTES_DRY_RUN` | `true` | true = preview only; false = real synchronization. | `TASKNOTES_DRY_RUN` |
| `BRIDGE_TASKNOTES_MAX_DELETES` | `0` | Legacy limit for unverified active-note removals; 0 blocks them (not confirmed permanent deletions). | `TASKNOTES_MAX_DELETES` |
| `BRIDGE_DELETE_PROTECTION` | `false` | Optional limit on confirmed permanent deletions in both directions. | — |
| `BRIDGE_DELETE_MAX_COUNT` | `50` | Maximum permanent deletions per cycle, when protection is enabled. | — |
| `BRIDGE_DELETE_MAX_PERCENT` | `50` | Maximum percentage of previously linked tasks (active and archived) per cycle, when protection is enabled. | — |
| `BRIDGE_SYNC_INTERVAL_SECONDS` | `30` | Wait after each cycle; range 5–86400 s. | `SYNC_INTERVAL_SECONDS` |
| `BRIDGE_HEALTH_MAX_AGE_SECONDS` | `900` | Maximum seconds since last successful cycle. | `HEALTH_MAX_AGE_SECONDS` |
| `BRIDGE_ARCHIVE_WARN_COUNT` | `10` | Warn when archive count reaches threshold. | `ARCHIVE_WARN_COUNT` |
| `BRIDGE_ARCHIVE_WARN_PERCENT` | `20` | Warn at this archive percentage (at least 10 active tasks). | `ARCHIVE_WARN_PERCENT` |
| `BRIDGE_ARCHIVE_MAX_COUNT` | `100` | Maximum reversible archives per cycle. | `ARCHIVE_MAX_COUNT` |
| `BRIDGE_ARCHIVE_MAX_PERCENT` | `80` | Maximum archive percentage (at least 10 active tasks). | `ARCHIVE_MAX_PERCENT` |
| `BRIDGE_LOG_LEVEL` | `INFO` | Docker log threshold: ERROR, WARNING, INFO, DEBUG, TRACE. | `LOG_LEVEL` |
| `BRIDGE_LOG_INCLUDE_TASK_TITLES` | `false` | Include titles in Docker logs. | `LOG_INCLUDE_TASK_TITLES` |
| `BRIDGE_LOG_INCLUDE_FIELD_CHANGES` | `false` | Include supported field changes in Docker logs. | `LOG_INCLUDE_FIELD_CHANGES` |

## Optional Gotify or ntfy

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `BRIDGE_GOTIFY_URL` | empty | Server base URL, not message/topic URL; empty disables. | `GOTIFY_URL` |
| `BRIDGE_GOTIFY_TOKEN` | empty | Application/access token; use protected endpoint. | `GOTIFY_TOKEN` |
| `BRIDGE_GOTIFY_TOKEN_FILE` | empty | Mounted token file inside container; overrides token. | `GOTIFY_TOKEN_FILE` |
| `BRIDGE_GOTIFY_ERROR_AFTER` | `3` | Notify after this many consecutive transient failures; critical incidents immediately. | `GOTIFY_ERROR_AFTER` |
| `BRIDGE_GOTIFY_REMINDER_SECONDS` | `3600` | Repeat unresolved incident after this many seconds; 0 disables reminders. | `GOTIFY_REMINDER_SECONDS` |
| `BRIDGE_NTFY_URL` | empty | Server base URL, not message/topic URL; empty disables. | `NTFY_URL` |
| `BRIDGE_NTFY_TOPIC` | empty | Private topic name; required when ntfy URL is set. | `NTFY_TOPIC` |
| `BRIDGE_NTFY_TOKEN` | empty | Application/access token; use protected endpoint. | `NTFY_TOKEN` |
| `BRIDGE_NTFY_TOKEN_FILE` | empty | Mounted token file inside container; overrides token. | `NTFY_TOKEN_FILE` |
| `BRIDGE_NTFY_ERROR_AFTER` | `3` | Notify after this many consecutive transient failures; critical incidents immediately. | `NTFY_ERROR_AFTER` |
| `BRIDGE_NTFY_REMINDER_SECONDS` | `3600` | Repeat unresolved incident after this many seconds; 0 disables reminders. | `NTFY_REMINDER_SECONDS` |
| `BRIDGE_NTFY_LOG_LEVEL` | `WARNING` | Notification threshold: ERROR, WARNING, INFO, DEBUG, TRACE. | `NTFY_LOG_LEVEL` |
| `BRIDGE_NTFY_NOTIFY_UNCHANGED` | `false` | Include unchanged cycles when level permits. | `NTFY_NOTIFY_UNCHANGED` |
| `BRIDGE_NTFY_INCLUDE_TASK_TITLES` | `false` | Include task titles (privacy opt-in). | `NTFY_INCLUDE_TASK_TITLES` |
| `BRIDGE_NTFY_INCLUDE_FIELD_CHANGES` | `false` | Include bounded supported field changes (privacy opt-in). | `NTFY_INCLUDE_FIELD_CHANGES` |
| `BRIDGE_GOTIFY_LOG_LEVEL` | `WARNING` | Notification threshold: ERROR, WARNING, INFO, DEBUG, TRACE. | `GOTIFY_LOG_LEVEL` |
| `BRIDGE_GOTIFY_NOTIFY_UNCHANGED` | `false` | Include unchanged cycles when level permits. | `GOTIFY_NOTIFY_UNCHANGED` |
| `BRIDGE_GOTIFY_INCLUDE_TASK_TITLES` | `false` | Include task titles (privacy opt-in). | `GOTIFY_INCLUDE_TASK_TITLES` |
| `BRIDGE_GOTIFY_INCLUDE_FIELD_CHANGES` | `false` | Include bounded supported field changes (privacy opt-in). | `GOTIFY_INCLUDE_FIELD_CHANGES` |

## Optional web administration

| Variable | Default | Description | Legacy alias |
|---|---|---|---|
| `BRIDGE_WEB_ENABLED` | `false` | Enable authenticated admin web interface. | — |
| `BRIDGE_WEB_BIND` | `127.0.0.1` | Host bind for optional port mapping (Compose only). | — |
| `BRIDGE_WEB_PORT` | `8083` | Host admin port (Compose only; container default 8081). | — |
| `BRIDGE_WEB_USERNAME` | `admin` | Admin username. | — |
| `BRIDGE_WEB_PASSWORD` | empty | Admin password (minimum 16 characters when enabled). | — |
| `BRIDGE_WEB_PASSWORD_FILE` | empty | Mounted admin password file inside container; takes precedence. | — |
| `BRIDGE_HISTORY_RETENTION_DAYS` | `30` | Private history retention, 1–365 days. | `HISTORY_RETENTION_DAYS` |
| `BRIDGE_HISTORY_INCLUDE_TASK_TITLES` | `true` | Record task titles in private history. | `HISTORY_INCLUDE_TASK_TITLES` |
| `BRIDGE_HISTORY_INCLUDE_FIELD_CHANGES` | `true` | Record supported field changes in history. | `HISTORY_INCLUDE_FIELD_CHANGES` |
| `BRIDGE_WEB_LISTEN` | `:8081` | Internal admin listener (host mapping expects port 8081). | — |


### Fixed/internal values

The supplied server uses `OPENTODO_ALLOW_SIGNUP=false`. The bridge image sets `OPENTODO_CONFIG=/data/config.json`; leave it at that location. The bundled CLI also understands upstream options such as `OPENTODO_PROFILE` and `OPENTODO_READ_ONLY` (not required for the stack); the latter is incompatible with bridge synchronization, use dry-run instead. `BRIDGE_ADMIN_DATA_DIR` is an internal test override (default `/data/bridge`), not a supported deployment setting. `TZ` remains the standard OS timezone internally.

Confirmed permanent deletions are enabled by default; only the optional permanent-deletion guard caps them. The archive thresholds and legacy unverified-removal limit are separate safeguards. Archive percent limits apply only at 10 or more active tasks. A deletion from a previously linked archive is confirmed with complete active and archive inventories and a second check of the absent resource. OpenTodo purges require an explicit sync tombstone. Concurrent restores, edited notes, invalid identity or failed inventories block irreversible changes. OpenTodo's native purge also removes attached data and trashed descendants; the bridge refuses a known trashed child that was not selected for deletion. At INFO or higher verbosity Gotify/ntfy include permanently deleted task titles even if general title logging is disabled. Use private destinations. The authenticated local history records task titles and supported field changes by default; old explicit ENV and saved settings are respected. Use valid numeric values; do not lower caps without considering pending work. System directories, credentials, bridge volume names and the storage backend must not be changed while an approved publication is pending.

For migration, keep existing volume mounts and stop the old bridge before deploying a new one. Do not use the example file to replace your live configuration. Legacy ENV values and persisted web settings retain their behavior.
