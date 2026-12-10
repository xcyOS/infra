# xcyOS -- Upstream Map (verified coordinates, pass 8: 2026-11-29)

Pass 8 (the v8 round) re-verified every load-bearing row online and
downloaded every template distfile to compute its sha256. It also found
four template-level errors that the v7 pass had missed: greetd 0.11.0 does
not exist (0.10.3 is current), tuigreet tags have no `v` prefix, walker
2.x has no Cargo feature flags, and waylock is a Zig project whose current
release needs Zig 0.17.1 while Void ships 0.13.

Pass 7 added the NIRI GROUP and verified it against the niri release
coverage, the void-packages template via the Odyssey mirror, and the
Arch/ALT package indexes for the companions.

Every upstream coordinate the project depends on, with the verified-current
value and where it is consumed. `xcy sync` is the only resolver; this file
records what "current" meant at the last audit so drift is visible in
review. `xcy upstream check --live` performs the same audit as a command.

## Kernel chain

Re-synced 2026-12-10 with `xcy sync kernel`: both patches passed the
gate against the cachyos-7.3.8-1 tarball (sha256 4e144ec0e943...), and
`version=7.3.8` landed in both kernel templates.

| Layer | Coordinate | Value (2026-12-10) | Consumed by |
|---|---|---|---|
| kernel.org | releases.json -> stable | **7.3.8** (mainline 7.4-rc6; LTS values as of 2026-12-05: 6.18.66 / 6.12.120 / 6.6.163) | xcy sync kernel; xcy upstream kernel |
| CachyOS/linux | releases.atom -> tag | **cachyos-7.3.8-1** (7.4-rc6-2 tracks the rc series) | xcy sync kernel |
| CachyOS/linux | expanded_assets/<tag> -> tarball | cachyos-7.3.8-1.tar.gz (+ .asc), 270 MB | template distfiles via upstream.env |
| CachyOS/kernel-patches | master/7.3/sched/ | 0001-bore-cachy.patch (**BORE 7.0.0**), 0001-prjc-cachy.patch | xcy sync kernel (XCYOS_SCHED selects) |
| CachyOS/kernel-patches | master/7.3/misc/ | dkms-clang.patch (+ acpi-call, aufs, handheld, rt-i915, nvidia/*, nvidia-580xx/*, r8125/* -- unused) | xcy sync kernel |
| firelzrd/bore-scheduler | (reference) | 7.0.0 stable / 7.0.1 testing | documented alternative to the CachyOS-carried BORE |
| void-packages | srcpkgs/linux7.3 | 7.3.7_1 when last read on 2026-12-05 (the 'linux' meta itself tracks 6.18.66_1) | bootstrap seed dotconfig |
| void-packages | srcpkgs/linux6.18 | 6.18.66_1 (fallback seed) | bootstrap |

## GPU drivers (Void, checked 2026-12-05; `xcy gpu`, ADR-X14)

| Package | Version | Repository | Notes |
|---|---|---|---|
| nvidia | 595.112.07_2 | nonfree | metapackage: -libs, -gtklibs, -dkms (`kernel-open/`), -firmware (GSP); Turing and newer |
| nvidia580 | 580.196.07_1 | nonfree | Maxwell to Volta (590 dropped them) |
| nvidia470 / nvidia390 | 470.256.02_2 / 390.157_7 | nonfree | Kepler / Fermi; frozen, not chosen automatically |
| nvidia-libs-32bit | 595.112.07_2 | multilib/nonfree | `--multilib` |
| nvidia-vaapi-driver | 0.0.16_1 | main | NVIDIA VA-API |
| mesa-dri, mesa-vulkan-{radeon,intel,nouveau}, mesa-vaapi | 26.2.8_1 | main | (+ -32bit in multilib) |
| linux-firmware-{amd,intel,nvidia} | 20260810_1 | main | pulled by linux-base |
| dkms | 3.3.0_1 | main | depends on linux-headers: ignored (10-xcyos-kernel.conf) |

## Hyprland ecosystem (16 templates; versions + sha256 verified against tarballs)

| Package | Version | sha256 (first 12) | Notes |
|---|---|---|---|
| hyprland | 0.57.2 | 0cdb163cb560 | C++26 -> clang; glaze v7.2.0; **lua55-devel** (0.57 embeds Lua >=5.5) |
| aquamarine | 0.16.0 | 42339c3096c9 | libliftoff DROPPED in 0.16 |
| hyprlang | 0.6.8 | d10a0778b646 | still a Hyprland build dep |
| hyprcursor | 0.1.14 | f835995a1225 | |
| hyprgraphics | 0.7.0 | fea19225b0bf | C++26 -> clang |
| hyprland-protocols | 0.8.0 | e41ab206d892 | still separate (not merged into Hyprland) |
| hyprlock | 0.9.7 | 01145790570f | the shared ext-session-lock-v1 locker for BOTH flavors |
| hypridle | 0.1.8 | 08703613cc33 | sdbus-c++ >= 0.2.0 |
| hyprpaper | 0.8.5 | d5868931dc48 | deps: hyprtoolkit + hyprwire |
| hyprpolkitagent | 0.2.0 | dcb1147e28ef | Qt-free since 0.2.x |
| xdg-desktop-portal-hyprland | 1.5.0 | 8f9eddad706b | -Dsystemd=disabled; pickers use hyprtoolkit |
| hyprutils | 0.14.4 | f8097938eee5 | SHADOWS Void 0.11.0 (< required 0.14.3) |
| hyprwayland-scanner | 0.4.6 | 05f55fd1a20d | SHADOWS Void 0.4.5 (old hyprutils soname) |
| hyprtoolkit | 0.7.0 | 7dc82a531537 | abseil-cpp, iniparser deps |
| hyprwire | 0.3.1 | 92a673d40ae6 | libffi |
| glaze | 7.2.0 | 17dba19ae63a | PINNED (Hyprland FetchContent pins v7.2.0); upstream glaze is at v9.1.0 but the pin stays |

Void-side ecosystem state: hyprpicker 0.4.7, hyprutils 0.11.0,
hyprwayland-scanner 0.4.5 are the only hyprwm packages in Void.

## Niri group (v8 -- 6 coordinates; the Rust desktop, ADR-044)

| Package | Version (pass 8, 2026-11-29) | Where verified | Notes |
|---|---|---|---|
| niri | **26.04** (2026-04-25) | Phoronix/LWN release coverage; niri-wm tags | blur (ext-background-effect), pointer warping, GPU profiling; **config includes added in 26.04** (the three-tier KDL model depends on it); template modeled on the void-packages niri template (maintainer A. J. Hesford) -- cargo + qemu helper, `--no-default-features --features dbus,xdp-gnome-screencast`, eudev/libseat/gtk4/adwaita deps |
| xwayland-satellite | **0.8.3** (2026-09-24) | upstream tags; Arch extra build date | niri integrates it since niri 25.08 (auto-spawn); meson+cargo build |
| ironbar | **0.19.0** from Void (not overlaid) | void-packages | our 0.19.1 overlay asked for a `pango` feature 0.19 no longer has; Void builds the full feature set (found on the first Void build, 2026-12-05) |
| walker | **2.9.3** (2026) | upstream tags; freshports tracking | multi-purpose launcher; 2.x has NO cargo feature flags; needs gtk4-layer-shell, protobuf/protoc and poppler-glib |
| greetd | **0.10.3** (2026) | kennylevinsen/greetd tags (GitHub mirror; sr.ht was 502 during the audit) | the Rust login manager; 0.11.0 does not exist; runit service via the xcy applet |
| tuigreet | **0.9.3** (2026) | tuigreet/tuigreet tags | console greeter; tags have NO `v` prefix; vendors its crate graph (cargo --locked) |

## Mango group and the Ly login manager (2026-12-05, ADR-X16/X17)

| Package | Version (2026-12-05) | Where verified | Notes |
|---|---|---|---|
| mango | **0.19.10** (2026-12-05) | mangowm/mango release tags (no `v` prefix); built and `mango -p`-validated in the lab VM | wlroots 0.20 + scenefx 0.5 + cJSON, all Void packages; `xcy sync mango` |
| ly | **1.5.0** (2026-10-04) | Codeberg fairyglade/ly releases; offline build in the lab VM | Zig 0.17 with the upstream `vendor.tar.zst`; Wayland-only, tty1, runit |
| zig0.17 | **0.17.1** | ziglang.org download index (sha256 published there) | official release build, repackaged; build dependency of Ly only |

Removed in v8: **waylock**. It is a Zig project, not Rust, and its current
release requires Zig 0.17.1 while Void ships 0.13; the v7 template used
`build_style=cargo` against a project with no `Cargo.toml`. The shared
locker is hyprlock (C++). baijia-suo (Rust, 0.1.0, unaudited) is tracked
as a candidate, not shipped.

niri facts pinned by the pass-8 audit (load-bearing for the design):

* `niri --session` is the documented non-systemd startup (imports the
  environment globally and starts D-Bus services -- niri wiki, Getting
  Started); `niri-session` is the systemd/dinit wrapper, which xcyOS
  never launches (the template vseds the desktop Exec to
  `xcyos-session niri` -- the Odyssey "desktop file fix", done at
  template level instead of a fork)
* screencasting goes through xdg-desktop-portal-gnome (the
  xdp-gnome-screencast cargo feature) + niri-portals.conf
* Xwayland via xwayland-satellite, integrated since niri 25.08
* config: KDL at ~/.config/niri/config.kdl; live reload never crashes on
  an invalid edit (last working state preserved); `niri validate` checks
  offline; includes shipped in 26.04

## NVIDIA

| Layer | Value (pass 8, 2026-11-29) |
|---|---|
| Latest driver series | 620 (newest release 620.70.10; 620.73.04 was pass-3's newest -- same 620 series, multiple sub-lines); 615/610/595 active; 580 legacy (580.196.11) |
| Open modules default since | 560 ("Installation will default to the open flavor") |
| Blackwell (RTX 5070 Ti) | open-only |
| Void package | nvidia / nvidia-dkms 595.112.07_2 (nonfree; stages kernel-open/*) |
| Policy | open modules + clang DKMS against ThinLTO kernel (ADR-015) |

## Void toolchain + base

| Item | Value |
|---|---|
| gcc | 14.2.1 (znver5 OK; znver6 needs 16) |
| llvm/clang | 21 (C++26 capable) |
| xbps-triggers | 0.131 (kernel-hooks trigger) |
| dracut hook | /etc/kernel.d/post-install/20-initramfs (via alternatives) |
| mklive | v0.26 (mkiso.sh / mknet.sh names; container ghcr.io/void-linux/void-mklive) |

## Toolchain support matrix (micro-arch)

| Flag | GCC | Clang |
|---|---|---|
| -march=znver4 | 13 | 17 |
| -march=znver5 | **14** | **19** |
| -march=znver6 | 16 | 21 |
