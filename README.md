# xcyOS/infra

How an image of [xcyOS](https://os.xcy.cx) is made. xcyOS is a Void Linux
(glibc, runit, xbps) distribution.

xcyOS ships two images, both with labwc as the live session:

* **premier** -- the xcyOS desktop: [syndr](https://github.com/xcyOS/syndr)
  (compositor) with [yarro](https://github.com/xcyOS/yarro) (shell) behind
  the [xcy-login](https://github.com/xcyOS/login) greeter;
* **mainstream** -- niri, Hyprland and mango with their shells.

The package list of each desktop is `xcyos-mklive/packages.<desktop>.txt`;
an image carries the desktops of its edition and installs them offline.

* `xcyos-mklive/` -- the patches to void-mklive and the files the image
  build adds.
* `docs/KERNEL.md` -- what the xcyOS kernel is made of and how a new
  release gets in; `docs/UPSTREAM-MAP.md` -- where each upstream comes from.
* `TOOLCHAIN.md` -- the parts of `xcy`, the program that drives the builds,
  the installer and the installed system. Its source is not in this
  repository; the `xcy` package is distributed as a binary.
* `EXPORT.md` -- the commit of the xcyOS source tree this was written
  from, and the SHA-256 of every file.

The package templates, the kernel's among them, are in
[xcyOS/pkgs](https://github.com/xcyOS/pkgs).

The tree is written by a tool, not by hand: changes made here are
overwritten by the next export.

Each file is under the license named in `NOTICE`.
