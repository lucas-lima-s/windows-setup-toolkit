# 01-windows-install

## Contents

- `autounattend.xml` — a minimal, hand-authored Windows 11 unattended-setup answer file:
  locale, the standard TPM/RAM/Secure Boot/CPU hardware-check bypass (via
  `HKLM\SYSTEM\Setup\LabConfig`), the public Windows 11 Pro generic setup key (not a license —
  see the inline comment in the file), and a local `Admin` account with no online-account
  prompts. No third-party script runs during setup.
- `unattend-recipe.md` — how to build a richer answer file (debloat, taskbar layout, theme,
  the options that mirror the rest of this package) using the public
  [Schneegans unattend generator](https://schneegans.de/windows/unattend-generator/), and what
  not to carry over from it.

## How to use it

This file is used **before Windows exists** — during installation from a USB drive:

1. Build a bootable USB with the official Windows 11 ISO (Rufus or Ventoy both work; Rufus is
   tracked in `manifests/programs.dev.json`).
2. Copy `autounattend.xml` to the **root** of the USB (same folder as `setup.exe`).
3. Boot from the USB — setup detects `autounattend.xml` automatically.
4. Setup runs without prompting: hardware-check bypass, a local `Admin` account (set a real
   password in the file before using it outside a throwaway VM), no Microsoft-account screens.
5. Once Windows is installed, run `apply-all.ps1` from the repository root to apply the rest of
   this package.

## Not part of `apply-all.ps1`

The master script runs after Windows is already installed. This file applies **before** that,
during Windows setup itself.
