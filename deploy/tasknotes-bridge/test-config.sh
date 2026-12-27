#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Canonical values survive configuration without interpreting secrets.
env -i PATH="$PATH" HERE="$here" BRIDGE_PUID=42 PUID=43 BRIDGE_WEBDAV_PASSWORD='test $(exit 11) " #; password' WEBDAV_PASSWORD=old BRIDGE_STORAGE=local BRIDGE_TZ=UTC TZ=Asia/Tokyo sh -ec '
  . "$HERE/config.sh"
  [ "$BRIDGE_PUID" = 42 ] && [ "$BRIDGE_WEBDAV_PASSWORD" = '\''test $(exit 11) " #; password'\'' ] && [ "$BRIDGE_STORAGE" = local ] && [ "$TZ" = UTC ]
'
# Old names are not translated, even if supplied directly to the container.
env -i PATH="$PATH" HERE="$here" PGID=42 WEBDAV_USERNAME=legacy TZ=Asia/Tokyo sh -ec '
  . "$HERE/config.sh"
  [ "${BRIDGE_PGID+x}" != x ] && [ "${BRIDGE_WEBDAV_USERNAME+x}" != x ] && [ "$BRIDGE_STORAGE" = webdav ] && [ "$TZ" = Europe/Berlin ]
'
if env -i PATH="$PATH" HERE="$here" BRIDGE_STORAGE=invalid sh -ec '. "$HERE/config.sh"'; then exit 1; fi
# Only canonical ENV locks editable settings. JSON/API identifiers remain stable.
printf '%s\n' '{"SYNC_INTERVAL_SECONDS":"45","HISTORY_INCLUDE_TASK_TITLES":"true","LOG_LEVEL":"DEBUG"}' > "$tmp/admin-settings.json"
env -i PATH="$PATH" HERE="$here" FIXTURE="$tmp" BRIDGE_SYNC_INTERVAL_SECONDS=90 SYNC_INTERVAL_SECONDS=7 HISTORY_INCLUDE_TASK_TITLES=false LOG_LEVEL=ERROR sh -ec '
  . "$HERE/observability.sh"
  . "$HERE/admin.sh"
  admin_dir=$FIXTURE
  admin_init
  admin_read_settings
  [ "$BRIDGE_SYNC_INTERVAL_SECONDS" = 90 ] && [ "$BRIDGE_HISTORY_INCLUDE_TASK_TITLES" = true ] && [ "$BRIDGE_LOG_LEVEL" = DEBUG ]
'
env -i PATH="$PATH" HERE="$here" FIXTURE="$tmp" BRIDGE_SYNC_INTERVAL_SECONDS= SYNC_INTERVAL_SECONDS=7 sh -ec '
  . "$HERE/observability.sh"
  . "$HERE/admin.sh"
  admin_dir=$FIXTURE
  admin_init
  admin_read_settings
  [ "$BRIDGE_SYNC_INTERVAL_SECONDS" = 45 ] && [ "$BRIDGE_TASKNOTES_DRY_RUN" = true ] && [ "$BRIDGE_TASKNOTES_MAX_DELETES" = 0 ]
'
echo "Canonical configuration, ignored legacy ENV and saved settings checks passed"
