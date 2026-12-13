# FORK.md — required fork-level changes to void-mklive (v3; driver notes
# updated v6 — the wrapper is now `xcy iso build`, native Rust, ADR-037)

mklive.sh flags cover packages, services, includes, kernel, base, title,
compression and repositories — but the following are HARDCODED upstream and
require editing the fork. All items verified against void-mklive master on
2026-11-26 (pass 3; version file "0.26"; upstream renamed
build-x86-images.sh -> mkiso.sh and mknetdir.sh -> mknet.sh in 2025).

## Pinned base and the xcyOS patches (2026-12-05)

The fork is void-mklive **3aa194bdea9c83de0b5d78fb889a88f000a44fab**
(2026-09-09), the commit Ryoku pins. Apply
`patches/0001-xcyos-label-and-offline-repo.patch`,
`patches/0002-xcyos-kernel-package.patch` and
`patches/0003-xcyos-squashfs-args.patch` (in that order; `xcy iso
prepare` does it; 0003 adds `XCYOS_SQUASHFS_ARGS`, which `--lab` sets to a
low zstd level; 0002 lets
`-v xcyos-kernel[-flavor]` through, ignores `linux` and `linux-headers`, and
maps KERNELVERSION to the module directory name) (generated against that
commit and dry-run tested). It renames the label to `XCYOS_LIVE` in the GRUB
entries and `-volid`, and adds the `XCYOS_ISO_ROOT_REPO` hook that copies
the signed offline repository to `/xcyos/repo` (Ryoku's
`mklive-root-repo.patch` does the same for `/ryoku/repo`). `xcy iso build`
refuses to run on an unpatched fork. The Limine layout is applied after
mklive by `xcy iso build` itself (pass 2), so no Limine change is needed
inside mklive.

## The complete branding checklist (the Neko-Void lesson: audit EVERY file
## upstream mklive injects — their ISO still ships a data/issue that says
## "Welcome to the Void Linux Live system")

| # | What | Where | Change |
|---|------|-------|--------|
| 1 | **Signing keys** | `keys/*.plist` | `copy_void_keys()` copies every `keys/*.plist` into `/var/db/xbps/keys` of host+target chroots and the ISO rootfs. Add the xcyOS repo key `<fingerprint>.plist` here — WITHOUT it, `xbps-install` inside the ISO rejects our signed repository, and `xcy install` would fail signature checks too (it copies the live system's keys into the target — v3 fix). This is the single mandatory change. |
| 2 | ISO volume id + boot label | `mklive.sh` (`-volid` and the GRUB `CDLABEL=` entry) | Done by `patches/0001` for the pinned commit, where these are the only two occurrences. The Limine config xcyOS writes in pass 2 uses `XCYOS_LIVE` too. |
| 3 | Boot message | `data/issue` | xcyOS ASCII + login hint (`anon` / `voidlinux` on the live session — the credentials live in `dracut/vmklive/adduser.sh`). `data/motd` is copied only if present (upstream ships none) — add one for a branded motd. |
| 4 | Splash | `data/splash.png` | Optional. Can also be overridden WITHOUT forking via the `SPLASH_IMAGE` env var (there is no splash CLI flag in mklive.sh — only mknet.sh has one). |
| 5 | Live defaults | `dracut/vmklive/adduser.sh` | Optional: hostname (`void-live`), live user (`anon`), password (`voidlinux`), groups. xcyOS keeps upstream defaults; add `seat` group membership there if the seatd-group session path is preferred over `seatd-launch`. |
| 6 | `version` file | `version` | Track fork revisions, e.g. `0.26-xcyos1`. |

## Optional hardening backports (the d77void patch set)

Their mklive.sh fork is ~106 lines of pure bug fixes — all worth porting:

* **squashfs robustness**: retry `umount` on EBUSY (10x), `e2fsck -fy` the
  ext3 `LiveOS/rootfs.img` before mksquashfs — a dirty ext3 journal makes
  the read-only live mount REFUSE to boot.
* **mkarchiso-style ISO layout** (`-partition_offset 16 --mbr-force-bootable
  -append_partition 2 C12A7328-... -appended_part_as_gpt -e
  --interval:appended_partition_2:all::`) — fixes a grey-screen boot hang
  on ~2011 Macs (coreboot/SeaBIOS payload limits).
* **grub.cfg search by label** before `--file` (faster, works with renamed
  volume ids).
* **musl `useradd -m` fix**: mount `/proc` in `$NEWROOT` inside
  `adduser.sh` — musl >= 1.2.6 `fgetxattr` fails the skel copy otherwise.
  (We are glibc-only for v1.0 — port it anyway; it is 3 lines.)

## What we deliberately do NOT change

* **`mkiso.sh` flavor lists** — bypassed entirely; `xcy iso build` is our
  flavor wrapper (the documented "write your own builder" extension point;
  upstream's own mkiso.sh is exactly this pattern for the official flavors).
* **`installer.sh`** — the dialog TUI remains available on the ISO for
  classic Void-style installs; `xcy install` (and `--guided`) is the
  xcyOS path, the one that sets up btrfs, Limine, snapper and LUKS.
* **dracut modules** — `vmklive`, `autoinstaller`, `netmenu` stay pristine:
  `live.autologin` (our session entry) and `root=live:` handling are exactly
  what they already implement.

## Live-boot behavior we rely on (verified)

* dmsquash-live mounts the inner ext3 `LiveOS/rootfs.img` read-only and
  builds the writable layer with kernel overlayfs (`rd.overlayfs=1` is
  appended by mklive itself).
* `live.autologin` -> `GETTY_ARGS="--noclear -a anon"` on agetty-tty1; our
  skel `.bash_profile` execs `xcyos-session` there.
* Initramfs is built with `--omit systemd` (runit live), `ahci`
  force-added; everything GPU lives in the rootfs, not the initrd.
* mklive produces NO checksum file — `xcy iso build` writes the `.sha256`
  and CI signs it (minisign, mirroring upstream `release.sh`).

## Space + runtime notes

* The squashfs stage materializes a 2x-rootfs-size ext3 image on the build
  host before compression — plan disk accordingly.
* `-I` includes have NO delete semantics and run BEFORE `cleanup_rootfs`
  (which removes `binutils xz device-mapper dhclient dracut-network
  openresolv` from the squashfs unless they are in `-p` or have reverse
  deps). GNU cp per-file merge: an `etc/...` entry overlays file-by-file,
  it does not replace the packaged `/etc` wholesale.
* Must run as root on Void (or in `ghcr.io/void-linux/void-mklive`), with
  loop devices available (`modprobe loop`).
* `-s zstd` (v3 default here) boots the live session noticeably faster than
  xz at ~10-15% larger squashfs; upstream ships xz. zstd is de-facto
  supported (passed raw to `mksquashfs -comp`) though undocumented.

## The live desktops' manifests (ADR-055, ADR-X24, ADR-X56)

The fork carries one package manifest per live desktop:
`packages.labwc.txt`, `packages.syndr.txt`, `packages.niri.txt`,
`packages.hyprland.txt` and `packages.mango.txt`.
`xcy iso build --live labwc|syndr|niri|hyprland|mango` picks the live
session (labwc unless asked; the edition must carry it) and seeds the
image's /etc/xcyos/session.conf accordingly. The rootfs-overlay ships BOTH
compositor skel configs on every flavor (4 KiB of KDL/Lua is cheaper
than a flavor-dependent critical path — the postsetup session-path gate
checks both).
