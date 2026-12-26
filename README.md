<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="assets/still/banner.svg"><img src="assets/banner.svg" alt="infra: how the image is made" width="100%"></picture></p>

# xcyOS image builder

How the xcyOS live image is made: the patches to void-mklive, the package list
of the image and the files added to the live system.

This repository is a copy. It is written from the xcyOS source tree by
`oxcy export`, `.oxcy-commit` names the commit, and `SHA256SUMS` lists every file.
A change made here is lost at the next export.

<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="assets/still/image-flow.svg"><img src="assets/image-flow.svg" alt="From Void to an image: void-mklive at one pinned commit, the patches, the package list, the added files, the image, the USB stick" width="100%"></picture></p>

| Path | What |
|---|---|
| `installation/mklive/patches/` | the patches to void-mklive, applied in order |
| `installation/mklive/packages.xcywm.txt` | the packages of the full image's live system |
| `installation/mklive/packages.online.txt` | the packages of the small one, which downloads the rest |
| `installation/mklive/rootfs-overlay/` | the files added to it |
| `installation/mklive/FORK.md` | the pinned void-mklive commit, and why each change is there |
| `system/srcpkgs/oxcy-keyring/files/oxcy.plist` | the public key of the xcyOS packages |

## Build an image

The xcyOS packages are not published yet, so these steps work only after the
first release.

You need a Void Linux machine with root, `git`, the package `oxcy` from the
xcyOS repository and `limine` from Void's own. In a clone of this repository:

```sh
oxcy iso prepare          # clones void-mklive, applies the patches, trusts the key
export XCYOS_REPO_URL=https://github.com/xcyOS/pkgs/releases/download/stable
sudo -E oxcy iso build --online
```

That makes the small image, whose installer downloads the system. The full image
installs without a network and carries its own signed repository, so it needs a
signing key of yours: `oxcy iso offline-repo --help`, then `oxcy iso build
--offline-repo DIR`.

## Licence

The image builder (`installation/mklive/`) and the key's file are BSD-2-Clause,
like void-mklive (Juan Romero Pardines and contributors); see `LICENSE`. This
page and the drawings in `assets/` are
[GPL-3.0-or-later](https://www.gnu.org/licenses/gpl-3.0.html); the letters in
the drawings are outlines of the fonts Geist, Geist Mono and Doto (OFL-1.1). The
`oxcy` program is GPL-3.0-or-later, and every package on an image keeps its own
licence.
