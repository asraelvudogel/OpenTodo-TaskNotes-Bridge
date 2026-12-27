# Design

Compose passes canonical names only. Shell scripts and the bridge-specific CLI read those names directly; there is no alias normalization or fallback to unprefixed environment variables. The web settings JSON/API keys are stable internal identifiers; the admin service reads BRIDGE_ + key, and the scheduler selects only prefixed ENV values for its fixed settings, then exports the resolved prefixed values. Empty editable ENV still delegates to saved settings/defaults. No persisted task or admin files are rewritten to rename settings.

The default sync/deletion/archive policies, storage backends, credentials/file precedence and health thresholds stay unchanged. Compatibility is fail-closed in auto and strict modes. The former warn policy is invalid. The documented update procedure requires stopping the bridge, backing up, replacing the Compose example and reviewing canonical settings in a dry-run before resuming.
