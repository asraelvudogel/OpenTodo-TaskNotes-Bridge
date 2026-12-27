#!/bin/sh
storage_probe() {
  case "${BRIDGE_STORAGE:-webdav}" in
    local) timeout 15 ot vault webdav --storage-check >/dev/null 2>&1 ;;
    webdav)
      password="${BRIDGE_WEBDAV_PASSWORD:-}"
      if [ -n "${BRIDGE_WEBDAV_PASSWORD_FILE:-}" ]; then password=$(cat "$BRIDGE_WEBDAV_PASSWORD_FILE") || return 1; fi
      code=$(curl --proto =https --silent --max-time 8 -o /dev/null -w '%{http_code}' --user "${BRIDGE_WEBDAV_USERNAME:-}:$password" -X PROPFIND -H 'Depth: 0' -H 'Content-Type: application/xml' --data '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/></d:prop></d:propfind>' "${BRIDGE_WEBDAV_TASKS_URL:-}") || return 1
      [ "$code" = 207 ];;
    *) return 1;;
  esac
}
