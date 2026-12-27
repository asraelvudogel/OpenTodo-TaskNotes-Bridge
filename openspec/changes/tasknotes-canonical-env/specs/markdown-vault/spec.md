## MODIFIED Requirements

### Requirement: Portable environment configuration
The bridge SHALL read only prefixed public deployment variables for bridge configuration. Empty editable environment values SHALL defer to persisted web settings or defaults. Persisted state and administrative setting identifiers SHALL remain stable.

#### Scenario: An old environment name is supplied
- **WHEN** an operator supplies an unprefixed legacy environment name without its canonical replacement
- **THEN** the bridge SHALL NOT use the old value or lock its corresponding web setting.

#### Scenario: A canonical override is supplied
- **WHEN** a non-empty canonical variable and a saved web setting differ
- **THEN** the canonical variable SHALL take precedence over the saved value.

### Requirement: Bridge compatibility gate
Before a scheduled or one-shot synchronization, the bridge SHALL check its actual CLI identity and authenticated server version. Auto mode SHALL validate changed or expired CLI/API identities before proceeding; strict mode SHALL additionally verify the built CLI fingerprint and expected server version. Explicit pins SHALL remain binding. The bridge SHALL reject unsupported compatibility modes and SHALL NOT publish changes after a rejected CLI or API probe.

#### Scenario: Former warn mode or broken probe
- **WHEN** the operator selects the removed warn mode or a compatibility probe fails
- **THEN** the bridge SHALL block sync and report unhealthy without discarding existing sync state.

#### Scenario: Compatible upgrade or recovery
- **WHEN** a new official server version passes the compatibility checks
- **THEN** the bridge SHALL record the approval and resume without resetting existing sync state.
