#!/bin/sh
# postsetup.sh — the mklive -x re-entry shim (v6).
# mklive requires an EXECUTABLE SCRIPT PATH for -x; everything after this
# line is `oxcy iso postsetup` (native Rust, ADR-037): build-info stamping,
# session-path verification, live-image pruning. Runs on the BUILD HOST
# with $1 = the rootfs mount point.
exec oxcy iso postsetup "$1"
