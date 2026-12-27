#!/bin/sh
# Only canonical deployment variables are read. TZ is internal OS configuration.
export TZ="${BRIDGE_TZ:-Europe/Berlin}"
export BRIDGE_STORAGE="${BRIDGE_STORAGE:-webdav}"
case "$BRIDGE_STORAGE" in
  webdav|local) ;;
  *) echo "Invalid BRIDGE_STORAGE (expected webdav or local)" >&2; exit 2;;
esac
