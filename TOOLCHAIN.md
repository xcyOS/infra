# The xcy toolchain

xcyOS is built, installed and maintained by one program, `xcy`, written in Rust
with no third-party crates. Its source is not part of this repository. This page
lists its parts, so the scripts here can be read with the tool that runs them in
mind.

## xcy

xcy — the xcyOS toolchain: one multi-call binary for the build, image, repository, install, session and health planes — twenty-two crates, std-only, edition 2024, built with the Rust Void ships (1.99).

## xcy-audit

xcy-audit — the integrity plane (v6, ADR-040): does the installed system still match what xbps thinks it installed?

## xcy-boot

xcy-boot — how an installed xcyOS boots (moved unchanged from xcy-install):

## xcy-challenge

xcy-challenge — reproducibility attestation, natively (v7, ADR-047).

## xcy-common

xcy-common — shared logic for the xcyOS toolchain (v5).

## xcy-desktop

xcy-desktop — desktop-side engines, NEW in v5.

## xcy-disk

xcy-disk — disks: partition tables, superblocks, the partitions already on a disk (moved unchanged from xcy-install and xcy-image):

## xcy-distro

xcy-distro — what xcyOS is made of: the tables the ISO, the offline repository, the installer and the running system must share.

## xcy-gate

xcy-gate — the authorization policy of xcyOS (ADR-X15).

## xcy-image

xcy-image — read distribution images natively (std-only).

## xcy-install

xcy-install — the installer (v5).

## xcy-iso

xcy-iso — the ISO plane: `xcy iso build|offline-repo|postsetup|verify|flash`.

## xcy-live

xcy-live — the live-system plane of the xcyOS Rust operating plane (v6).

## xcy-net

xcy-net — the network (moved unchanged from xcy-live):

## xcy-ops

xcy-ops — the build/sync/repository engine.

## xcy-power

xcy-power — memory and screen power (moved unchanged from xcy-live):

## xcy-qa

xcy-qa — the automated boot-QA plane (ADR-048, ADR-X11).

## xcy-secure

xcy-secure — what guards the system and its user (moved unchanged from xcy-live):

## xcy-state

xcy-state — moving an installed system from one state to another and back (moved unchanged from xcy-install):

## xcy-sys

xcy-sys — the one crate of the xcy workspace that may use `unsafe` (ADR-X15).

## xcy-sysmaint

xcy-sysmaint — the system-maintenance applets (v7).

## xcy-tui

xcy-tui — full-screen terminal programs without a dependency tree.

22 crates, 312 source files.
