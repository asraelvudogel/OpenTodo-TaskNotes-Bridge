#!/bin/sh
# ntfy JSON publishing: optional token (file takes precedence), no redirects,
# no response body or raw diagnostic, and a bounded UTF-8 message body.
ntfy_send() (
  nt_title=$1 nt_message=$2 nt_priority=$3
  case "${BRIDGE_NTFY_URL:-}" in http://*|https://*) ;; *) return 1;; esac
  case "$BRIDGE_NTFY_URL" in *\?*|*\#*|*@*|*[[:space:]]*) return 1;; esac
  case "${BRIDGE_NTFY_TOPIC:-}" in ''|*[!A-Za-z0-9_-]*) return 1;; esac
  [ "${#BRIDGE_NTFY_TOPIC}" -le 64 ] || return 1
  nt_token=${BRIDGE_NTFY_TOKEN:-}
  if [ -n "${BRIDGE_NTFY_TOKEN_FILE:-}" ]; then
    nt_token=$(cat "$BRIDGE_NTFY_TOKEN_FILE" 2>/dev/null) || return 1
    [ -n "$nt_token" ] || return 1
  fi
  case "$nt_token" in *[!A-Za-z0-9._~-]*) return 1;; esac
  # Map the shared Gotify-style priority to ntfy's 1–5 scale.
  case "$nt_priority" in
    0) nt_priority=1;; 2) nt_priority=3;; 3) nt_priority=2;;
    5|6) nt_priority=4;; 8) nt_priority=5;; *) return 1;;
  esac
  # ntfy defaults to 4096 message bytes. Preserve complete Unicode characters,
  # prioritize archival titles (already first), and indicate truncation.
  nt_payload=$(printf '%s' "$nt_message" | jq -Rsc --arg topic "$BRIDGE_NTFY_TOPIC" --arg title "$nt_title" --argjson priority "$nt_priority" '
    def fit($n): if utf8bytelength <= $n then . else .[0:((length * $n / utf8bytelength)|floor)] | fit($n) end;
    (if utf8bytelength > 4096 then (fit(4000) + "\n… (truncated; see local history)") else . end) as $message |
    {topic:$topic,title:$title,message:$message,priority:$priority}') || return 1
  # A token must not appear in argv, the URL, logs or persisted diagnostics.
  nt_code=$(
    { if [ -n "$nt_token" ]; then printf 'Authorization: Bearer %s\n' "$nt_token"; fi; } |
      curl -q --proto =http,https --silent --max-time 8 --connect-timeout 4 --max-redirs 0 -o /dev/null -w '%{http_code}' -H @- -H 'Content-Type: application/json' --data-binary "$nt_payload" "${BRIDGE_NTFY_URL%/}/" 2>/dev/null
  ) || return 1
  case "$nt_code" in 2[0-9][0-9]) return 0;; *) return 1;; esac
)

notification_send() {
  case "$notify_provider" in gotify) gotify_send "$@";; ntfy) ntfy_send "$@";; *) return 1;; esac
}

# One subshell per provider isolates all temporary variables and delivery state.
notification_cycle() (
  notify_provider=$1
  case "$notify_provider" in
    gotify)
      [ -n "${BRIDGE_GOTIFY_URL:-}" ] || return 0
      notify_level=$BRIDGE_GOTIFY_LOG_LEVEL notify_unchanged=$BRIDGE_GOTIFY_NOTIFY_UNCHANGED
      notify_titles=$BRIDGE_GOTIFY_INCLUDE_TASK_TITLES notify_fields=$BRIDGE_GOTIFY_INCLUDE_FIELD_CHANGES
      notify_threshold=$BRIDGE_GOTIFY_ERROR_AFTER notify_cooldown=$BRIDGE_GOTIFY_REMINDER_SECONDS
      notify_credential=${BRIDGE_GOTIFY_TOKEN:-} notify_file=${BRIDGE_GOTIFY_TOKEN_FILE:-};;
    ntfy)
      [ -n "${BRIDGE_NTFY_URL:-}" ] || return 0
      [ -n "${BRIDGE_NTFY_TOPIC:-}" ] || return 1
      notify_level=$BRIDGE_NTFY_LOG_LEVEL notify_unchanged=$BRIDGE_NTFY_NOTIFY_UNCHANGED
      notify_titles=$BRIDGE_NTFY_INCLUDE_TASK_TITLES notify_fields=$BRIDGE_NTFY_INCLUDE_FIELD_CHANGES
      notify_threshold=$BRIDGE_NTFY_ERROR_AFTER notify_cooldown=$BRIDGE_NTFY_REMINDER_SECONDS
      notify_credential=${BRIDGE_NTFY_TOKEN:-} notify_file=${BRIDGE_NTFY_TOKEN_FILE:-};;
    *) return 1;;
  esac
  if [ -n "$notify_file" ]; then
    notify_credential=$(cat "$notify_file" 2>/dev/null) || notify_credential=
  fi
  gt_sent=false
  notification_update || return 1
  notification_cycle_summary
)

notification_update() {
  gt_threshold=$notify_threshold
  gt_cooldown=$notify_cooldown
  case "$gt_threshold" in ''|0*|*[!0-9]*) return 1;; esac
  case "$gt_cooldown" in ''|*[!0-9]*) return 1;; esac
  [ "${#gt_threshold}" -le 6 ] && [ "${#gt_cooldown}" -le 8 ] || return 1
  gt_path="/data/bridge/$notify_provider.json"
  gt_now=$(date +%s)
  gt_active= gt_last=0 gt_retry=0 gt_target=
  # Bind delivery history to the endpoint and configured credential (without
  # storing the secret); changing targets starts a fresh incident history.
  if [ "$notify_provider" = gotify ]; then
    gt_hash=$(printf '%s\0' "$BRIDGE_GOTIFY_URL" "$notify_credential" | sha256sum) || return 1
  else
    gt_hash=$(printf '%s\0' "$BRIDGE_NTFY_URL" "$BRIDGE_NTFY_TOPIC" "$notify_credential" | sha256sum) || return 1
  fi
  gt_target=${gt_hash%% *}
  if [ -r "$gt_path" ] && jq -e --arg target "$gt_target" '.target==$target and (.active|type=="string") and ([.last,.retry]|all(type=="number" and .>=0 and floor==.))' "$gt_path" >/dev/null 2>&1; then
    gt_active=$(jq -r '.active' "$gt_path") || return 1
    gt_last=$(jq -r '.last' "$gt_path") || return 1
    gt_retry=$(jq -r '.retry' "$gt_path") || return 1
  fi
  gt_sent=false
  gt_incident=$reason
  gt_severity=ERROR
  case "$gt_incident" in degraded|conflict) gt_severity=WARNING;; ok) gt_severity=ERROR;; esac
  enabled_level "$gt_severity" "$notify_level" || return 0
  # A single transient network failure need not wake the operator. Once an
  # incident has been reported, only an actually healthy cycle clears it.
  if [ "$gt_incident" = temporary-failure ] && [ "$failures" -lt "$gt_threshold" ]; then return 0; fi
  if [ "$gt_incident" = ok ] && [ -z "$gt_active" ]; then return 0; fi
  if [ "$gt_incident" = "$gt_active" ]; then
    [ "$gt_cooldown" -gt 0 ] && [ "$((gt_now-gt_last))" -ge "$gt_cooldown" ] || return 0
  fi
  [ "$gt_now" -ge "$gt_retry" ] || return 0
  gt_priority=8
  case "$gt_incident" in
    ok) gt_title="TaskNotes Bridge: recovered"; gt_message="Synchronization is healthy again (mode: $mode). Previous incident: $gt_active."; gt_priority=3;;
    degraded) gt_title="TaskNotes Bridge: partial sync"; gt_message="$quarantined tracked TaskNote(s) held safely because their identity is invalid. Other tasks continue to sync. See bridge logs."; gt_priority=6;;
    file-locked) gt_title="TaskNotes Bridge: WebDAV file locked"; gt_message="Pending journal retained; $locked locked, $pending pending mutation(s). Automatic retry is scheduled.";;
    *) gt_title="TaskNotes Bridge: $gt_incident"; gt_message="Bridge incident: $gt_incident (mode: $mode, consecutive failures: $failures, conflicts: $conflicts). See bridge logs and health.json.";;
  esac
  gt_sent=true
  if [ "$report_ok" = true ] && [ "$gt_incident" != ok ]; then
    gt_inc_titles=false gt_inc_deleted=false
    truthy "$notify_titles" && gt_inc_titles=true
    if enabled_level INFO "$notify_level" && [ "$mode" = sync ]; then gt_inc_deleted=true; fi
    if [ "$gt_inc_titles" = true ] || [ "$gt_inc_deleted" = true ]; then
      gt_message="$gt_message
$(event_message "$gt_inc_titles" false false "$gt_inc_deleted")"
    fi
  fi
  if notification_send "$gt_title" "$gt_message" "$gt_priority"; then
    if [ "$gt_incident" = ok ]; then gt_active=; else gt_active=$gt_incident; fi
    gt_last=$gt_now; gt_retry=0
    echo "Bridge $notify_provider: notification delivered ($gt_incident)" >&2
  else
    gt_retry=$((gt_now+60))
    echo "Bridge $notify_provider: delivery failed; will retry (sync unaffected)" >&2
  fi
  gt_tmp=$(mktemp "/data/bridge/.$notify_provider.XXXXXX") || return 1
  if ! jq -n --arg active "$gt_active" --arg target "$gt_target" --argjson last "$gt_last" --argjson retry "$gt_retry" '{active:$active,target:$target,last:$last,retry:$retry}' > "$gt_tmp" || ! mv -f "$gt_tmp" "$gt_path"; then
    rm -f "$gt_tmp"; return 1
  fi
}

notification_cycle_summary() {
  [ "${gt_sent:-false}" = false ] || return 0
  severity=$(event_level) || return 1
  # Critical incident/recovery notifications remain under persistent dedup.
  if [ "$reason" != ok ]; then
    # DEBUG/TRACE explicitly opted into every cycle can see deduplicated
    # incidents as quiet summaries; normal notification levels stay quiet.
    if ! enabled_level DEBUG "$notify_level" || ! truthy "$notify_unchanged"; then return 0; fi
    severity=DEBUG
  fi
  enabled_level "$severity" "$notify_level" || return 0
  if [ "$severity" = DEBUG ]; then truthy "$notify_unchanged" || return 0; fi
  gt_titles=false gt_fields=false gt_trace=false gt_delete_titles=false
  if enabled_level INFO "$notify_level" && [ "$mode" = sync ]; then gt_delete_titles=true; fi
  truthy "$notify_titles" && gt_titles=true
  if enabled_level DEBUG "$notify_level" && truthy "$notify_fields"; then gt_fields=true; fi
  [ "$notify_level" != TRACE ] || gt_trace=true
  gt_pr=2
  case "$severity" in WARNING) gt_pr=5;; DEBUG|TRACE) gt_pr=0;; esac
  notification_send "TaskNotes Bridge: $severity ($mode)" "$(event_message "$gt_titles" "$gt_fields" "$gt_trace" "$gt_delete_titles")" "$gt_pr" || return 1
}
