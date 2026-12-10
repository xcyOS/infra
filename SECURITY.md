# Security

xcyOS has no public release yet. Nothing here has run on other people's
machines, and there is no supported version to patch. This file says how
to report a problem and what the project treats as one.

## Reporting

Use GitHub's private reporting on this repository: **Security → Report a
vulnerability** at <https://github.com/xcycx/xcyOS-infra/security/advisories/new>.
Please do not open a public issue for something that lets one user of a
machine become another, or lets a network peer in.

Say what you did, what happened, and on which commit or image
(`cat /etc/xcyos-build-info` on a live image).

## What counts

* `xcy` commands that run as root: the installer, `xcy update`,
  `xcy rollback`, `xcy boot`, `xcy svc`, `xcy gate`, and everything the
  settings application reaches through polkit.
* What an image ships: file modes and owners, set-uid programs, enabled
  services, the firewall's default rules, repository keys and how the
  installer pins them (ADR-X25).
* The package templates in `xcyos-packages/`: a checksum that is not
  checked, a source fetched over plain HTTP.

A defect in a Void package or in an upstream project is theirs to fix;
tell them, and tell us if xcyOS's configuration makes it worse.

## What is not shipped

`xcy lab-agent` is a root shell on a serial port for the test harness
(ADR-X33). It acts only on a machine whose firmware serial number is a
lab token, and its service exists only in images built with `xcy iso
build --lab`. `xcy selftest` fails when a package or an overlay file
names it. A lab image is not a release image.
