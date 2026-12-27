# Remove pre-beta configuration aliases

## Why

The bridge has one operator before the public beta. Supporting two names for each environment option obscures precedence and makes Compose, the CLI and the scheduler harder to maintain.

## What changes

- Accept only `BRIDGE_*` and `OPENTODO_*` deployment environment variables; map time zones to the process's standard TZ internally.
- Remove the obsolete Dockhand Compose duplicate and one-time repository migration workflow.
- Remove the explicit compatibility-probe bypass (`warn`); failed checks always block synchronization. Keep automatic and strict checks.
- Preserve task identity, pending journals, volume names, archive/deletion guards and saved web settings. This is a breaking environment configuration change, not a data migration.
