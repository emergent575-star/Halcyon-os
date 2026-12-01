# Lantern OS 1.0 Beta "Ember"

A **touch-first Linux** with its own look: phone-style home screen, swipe-up app
drawer, swipe-down quick settings, lock screen with PIN pad, and an on-screen
keyboard. It runs on touchscreen tablets, 2-in-1 laptops and regular PCs (mouse
and keyboard work too). Built on **Ubuntu 24.04 LTS** and the **Phosh** mobile
shell (the one used by postmarketOS, Mobian and the Librem 5), completely
re-skinned as Lantern.

## Screenshots

| Lantern Hub | App drawer | Lock screen |
|---|---|---|
| ![Hub](screenshots/1-lantern-hub.png) | ![Apps](screenshots/2-app-drawer.png) | ![Lock](screenshots/3-lock-screen.png) |

## Download

**[Get the ISO from the `lantern-iso` branch](https://github.com/emergent575-star/Halcyon-os/tree/lantern-iso)**: it's split into pieces (GitHub's 100 MB file limit) with one-click join scripts.

## The Lantern look
- **Amber-on-night design**: glowing amber accents, Manrope type, frosted tiles.
- **Sky-lantern wallpapers** for portrait (phone) and landscape (tablet/PC).
- **Lantern shell theme** covering the top bar, quick settings, app drawer, task
  switcher, lock screen, PIN keypad, notifications, power menu and volume popups.
- **Lantern Hub**: a touch-friendly home for setup (install, apps, Firefox,
  updates, Wi-Fi, wallpaper, display size, night mode, large text).
- Branded boot menu, boot splash, login screen and installer.

## What's included
| | |
|---|---|
| Shell | Phosh 0.38 + phoc compositor, on-screen keyboard, gestures, auto-rotate (iio-sensor-proxy) |
| Phone apps | Calls, Messages (Chatty), Contacts, Camera (Snapshot), Maps, Weather, Clocks, Calendar, Calculator |
| Everyday apps | Web browser (GNOME Web), Files (Portfolio), Photos (Loupe), Music (Amberol), Text Editor, Console, System Usage |
| Apps store | GNOME Software with Flatpak (enable Flathub in Lantern Hub) |
| System | Linux 7.0 HWE kernel + firmware, Wi-Fi, Bluetooth, mobile data (ModemManager), haptics (feedbackd), zram, firewall on, automatic security updates |
| Installer | Calamares: erase disk or manual, ext4/btrfs/xfs, optional encryption |
| Boot | Hybrid ISO: BIOS + UEFI with Secure Boot |

## Try it
1. Flash `lantern-os-1.0-beta-amd64.iso` to a USB stick (8 GB+) with balenaEtcher or Rufus (DD mode).
2. Boot it → **Try or Install Lantern OS**.
3. Swipe up (or click the bar at the bottom) for apps; open **Lantern Hub** → **Install Lantern**.

**Gestures:** swipe up from the bottom bar = apps & running apps · swipe down from the top = quick settings ·
tap the keyboard icon in the bottom bar = on-screen keyboard.

## Not a phone ROM
Lantern is an x86-64 (PC/tablet) system. Phones need a build made for each specific
model (different kernel, drivers and bootloader), so it can't be flashed onto an
Android phone as-is.

## Build it
On Ubuntu 24.04, as root:
```bash
debootstrap --arch=amd64 --variant=minbase --components=main,restricted,universe,multiverse noble /build/lantern/chroot http://archive.ubuntu.com/ubuntu/
./scripts/10-install-packages.sh
./scripts/20-configure.sh
./scripts/30-make-iso.sh      # → /build/lantern/out/lantern-os-1.0-beta-amd64.iso
```

`overlay/usr/share/lantern/shell/lantern-shell.css` is the shell theme; `overlay/usr/bin/lantern-hub` is the Hub app;
`assets/` has the logo, wordmark and wallpaper generator.
