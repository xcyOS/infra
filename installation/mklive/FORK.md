# FORK.md: what xcyOS changes in void-mklive

`mklive.sh` flags cover packages, services, includes, kernel, base, title,
compression and repositories. The rest is hardcoded upstream and is changed by
the patches here; `oxcy iso build` drives it (ADR-037).

## Pinned base and patches

The fork is void-mklive **3aa194bdea9c83de0b5d78fb889a88f000a44fab**
(2026-09-09), the commit Ryoku pins. `oxcy iso prepare` applies `patches/` in
order, and `oxcy iso build` refuses to run on an unpatched fork:

| Patch | What it does |
|---|---|
| `0001-xcyos-label-and-offline-repo.patch` | the label `XCYOS_LIVE` in the GRUB entries and `-volid`; the `XCYOS_ISO_ROOT_REPO` hook that copies the signed offline repository to `/oxcy/repo` |
| `0002-linux-xcyos-package.patch` | lets `-v linux-xcyos[-flavor]` through, ignores `linux` and `linux-headers`, maps KERNELVERSION to the module directory name |
| `0003-xcyos-squashfs-args.patch` | `XCYOS_SQUASHFS_ARGS`, which `--lab` sets to a low zstd level |
| `0004-xcyos-live-defaults.patch` | the live system is `oxcy-live` with the password `oxcy` |
| `0005-xcyos-flat-squashfs.patch` | squashes the system itself instead of an ext3 image of it |
| `0006-xcyos-initramfs-modules.patch` | `XCYOS_INITRAMFS_MODULES`: the online image leaves the `autoinstaller` module out of its initramfs |

`oxcy iso build` applies the Limine layout after mklive (pass 2), so mklive needs
no change for it.

## The branding checklist

Audit every file mklive injects: another Void derivative's ISO still says
"Welcome to the Void Linux Live system" from `data/issue`.

| # | What | Where | Change |
|---|------|-------|--------|
| 1 | **Signing keys** | `keys/*.plist` | `copy_void_keys()` copies every `keys/*.plist` into `/var/db/xbps/keys` of host+target chroots and the ISO rootfs. Add the xcyOS repo key `<fingerprint>.plist` here — without it `xbps-install` inside the ISO rejects our signed repository, and so does `oxcy install`, which copies the live system's keys into the target. The one mandatory change. |
| 2 | ISO volume id + boot label | `mklive.sh` (`-volid` and the GRUB `CDLABEL=` entry) | Done by `patches/0001` for the pinned commit, where these are the only two occurrences. The Limine config xcyOS writes in pass 2 uses `XCYOS_LIVE` too. |
| 3 | Boot message | `data/issue` | xcyOS ASCII + login hint (`anon` / `oxcy` on the live session — the credentials live in `dracut/vmklive/adduser.sh`). `data/motd` is copied only if present (upstream ships none) — add one for a branded motd. |
| 4 | Splash | `data/splash.png` | Optional. Can also be overridden WITHOUT forking via the `SPLASH_IMAGE` env var (there is no splash CLI flag in mklive.sh — only mknet.sh has one). |
| 5 | Live defaults | `dracut/vmklive/adduser.sh` | Done by `patches/0004`: hostname `oxcy-live`, password `oxcy` (root and the live user), sudoers file `99-xcyos-live` and polkit rules `oxcy-live.rules`; the live user stays `anon`. Optional: add `seat` group membership there if the seatd-group session path is preferred over `seatd-launch`. |
| 6 | `version` file | `version` | Track fork revisions, e.g. `0.26-xcyos1`. |

## Optional backports (from d77void's mklive.sh)

* Retry `umount` on EBUSY (10 times).
* The mkarchiso ISO layout (`-partition_offset 16 --mbr-force-bootable
  -append_partition 2 C12A7328-... -appended_part_as_gpt -e
  --interval:appended_partition_2:all::`): fixes a grey-screen boot hang on
  Macs of about 2011 (coreboot/SeaBIOS payload limits).
* `grub.cfg` searches by label before `--file`: faster, and it works with
  renamed volume ids.
* Mount `/proc` in `$NEWROOT` inside `adduser.sh` for musl >= 1.2.6, whose
  `fgetxattr` otherwise fails the skel copy (we are glibc-only).

## What we deliberately do NOT change

* **`mkiso.sh` flavor lists**: bypassed; `oxcy iso build` is our flavor
  wrapper, the extension point upstream documents.
* **`installer.sh`** — the dialog TUI remains available on the ISO for
  classic Void-style installs; `oxcy install` (and `--guided`) is the
  xcyOS path, the one that sets up btrfs, Limine, snapper and LUKS.
* **dracut modules** — `vmklive`, `autoinstaller`, `netmenu` stay pristine
  (the online image leaves `autoinstaller` out, patch 0006):
  `live.autologin` (our session entry) and `root=live:` handling are exactly
  what they already implement.

## Live-boot behavior we rely on (verified)

* dmsquash-live finds `/usr` at the top of the squashfs (patch 0005), binds
  it at `/run/rootfsbase` and builds the writable layer with kernel
  overlayfs when the command line says `rd.live.overlay.overlayfs=1` (or
  `rd.overlay=1`), which our menus (oxcy-iso layout.rs) pass. No dracut module
  reads the `rd.overlayfs=1` that upstream mklive appends.
* `live.autologin` -> `GETTY_ARGS="--noclear -a anon"` on agetty-tty1;
  `/etc/profile.d/oxcy-session.sh` (oxcy-defaults) execs
  `oxcy-session` on tty1 for uid >= 1000.
* Initramfs is built with `--omit systemd` (runit live), `ahci`
  force-added; everything GPU lives in the rootfs, not the initrd.
* mklive produces NO checksum file — `oxcy iso build` writes the `.sha256`,
  and a detached GPG `.sha256.asc` beside it when `XCYOS_SIGN_KEY` is set.

## Space + runtime notes

* The squashfs is made from the rootfs directly, in 256 KiB zstd blocks
  (`driver::squashfs_args`): 1,612 MiB where the ext3 image in 128 KiB
  blocks made 1,649, on a 3.6 GiB rootfs of the manifest's packages.
* `-I` includes have NO delete semantics and run BEFORE `cleanup_rootfs`
  (which removes `binutils xz device-mapper dhclient dracut-network
  openresolv` from the squashfs unless they are in `-p` or have reverse
  deps). GNU cp per-file merge: an `etc/...` entry overlays file-by-file,
  it does not replace the packaged `/etc` wholesale.
* Must run as root on Void (or in `ghcr.io/void-linux/void-mklive`), with
  loop devices available (`modprobe loop`).
* `-s zstd` (the default here) boots the live session noticeably faster than
  xz at ~10-15% larger squashfs; upstream ships xz. zstd is de-facto
  supported (passed raw to `mksquashfs -comp`) though undocumented.

## The live desktop's manifest (ADR-055, ADR-X56, ADR-X78)

The fork carries one package manifest, `packages.xcywm.txt` (ADR-X72
dropped the other desktops, ADR-X78 labwc).
