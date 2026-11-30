# Halcyon OS 1.1 Beta "Dawn"

A polished desktop Linux distribution built on **Ubuntu 24.04 LTS**, with a
GNOME 46 desktop and no snaps. It is designed to be installed and used every
day: same packages, drivers, security updates and tutorials as Ubuntu, with
a calmer look and better out-of-the-box defaults.

## What's in it

| Area | What you get |
|---|---|
| Base | Ubuntu 24.04 LTS (noble): main, universe, restricted, multiverse; security updates through 2029 |
| Kernel | Linux 7.0 HWE kernel + full `linux-firmware`, Intel/AMD microcode |
| Desktop | GNOME 46 on Wayland (X11 session available), bottom dock, AppIndicators, desktop icons, **window tiling assistant** |
| Look | Custom Halcyon wallpaper (light + dark), Yaru-blue theme & icons, Inter + JetBrains Mono fonts, branded boot splash, GRUB menu and login screen |
| Apps | GNOME Web, LibreOffice (Writer/Calc/Impress), VLC, Rhythmbox, Loupe, Evince, Text Editor, Terminal, Files, Calculator, Calendar, Weather, Clocks, Camera, Disks, System Monitor, Transmission, Simple Scan, GParted |
| Software | GNOME Software with **Flatpak** support (Flathub one click away), apt, `.deb` |
| Safety | Firewall (ufw) on by default, unattended security upgrades, **Timeshift** snapshots, **Déjà Dup** backups, optional full-disk encryption (LUKS2) |
| Hardware | Printing (CUPS, HPLIP, Gutenprint, driverless IPP), scanning, Bluetooth, fingerprint readers, VPN (OpenVPN, OpenConnect, PPTP), NVIDIA/other drivers via *Additional Drivers*, zram swap, power profiles, firmware updates (fwupd) |
| Media | GStreamer good/bad/ugly/libav, ffmpeg, VA-API |
| Installer | Calamares (erase disk, manual partitioning, ext4/btrfs/xfs, encryption, swapfile) |
| Boot | Hybrid ISO: BIOS + UEFI, **Secure Boot** via Ubuntu's signed shim/GRUB |
| First run | *Welcome* app: install, Firefox (official Mozilla repo), Flathub, updates, drivers, snapshots, backups, dark mode, dock position |

## Download

**[Get the ISO from the `iso` branch](https://github.com/emergent575-star/Halcyon-os/tree/iso)**: it's split into 22 pieces (GitHub's 100 MB file limit) with one-click join scripts for Windows, macOS and Linux.

## Install

1. Write the ISO to a USB stick (8 GB+) with **balenaEtcher**, **Rufus** (DD mode), or:
   ```bash
   sudo dd if=halcyon-os-1.1-beta-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
   ```
2. Boot from the USB stick → **Try or Install Halcyon OS**.
3. Click **Install** in the Welcome window (or the *Install Halcyon OS* icon in the dock).

Requirements: 64-bit PC, 4 GB RAM (2 GB minimum), 20 GB disk.

## Build it yourself

On an Ubuntu 24.04 host, as root:

```bash
apt-get install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools imagemagick
debootstrap --arch=amd64 --variant=minbase --components=main,restricted,universe,multiverse noble /build/chroot http://archive.ubuntu.com/ubuntu/
CH=/build/chroot ./scripts/10-install-packages.sh
CH=/build/chroot ./scripts/20-configure.sh
CH=/build/chroot ./scripts/30-make-iso.sh     # → /build/out/halcyon-os-1.1-beta-amd64.iso
```

## Layout

```
config/packages.list     every package in the image
overlay/                 files copied into the system (branding, defaults, installer config, Welcome app)
assets/                  logo, wordmark, wallpapers (SVG sources + PNG renders)
iso/grub/                live-USB boot menu and GRUB theme
scripts/                 build steps
```

Halcyon OS is an independent project built on Ubuntu; it is not affiliated with or endorsed by Canonical.
