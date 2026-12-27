# Source layout

Bridge-specific files and modified upstream files are stored here. Unmodified upstream dependencies are fetched at the exact commit in UPSTREAM_COMMIT by scripts/assemble.sh. The upstream AGPL-3.0 license applies; upstream attribution and file headers are retained.

Build with scripts/assemble.sh /tmp/bridge-build, then run Docker or Go builds from that directory. The old fork retains historical commits and releases.
