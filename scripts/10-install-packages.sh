#!/bin/bash
# Installs the package set into the chroot. Run on the build host as root.
set -euo pipefail
CH=${CH:-/build/chroot}
HERE=$(cd "$(dirname "$0")/.." && pwd)

mount_chroot() {
  mountpoint -q $CH/proc    || mount -t proc proc $CH/proc
  mountpoint -q $CH/sys     || mount -t sysfs sys $CH/sys
  mountpoint -q $CH/dev     || mount --bind /dev $CH/dev
  mountpoint -q $CH/dev/pts || mount --bind /dev/pts $CH/dev/pts
  mountpoint -q $CH/run     || mount -t tmpfs tmpfs $CH/run
}
mount_chroot
cp /etc/resolv.conf $CH/etc/resolv.conf 2>/dev/null || true

cat > $CH/etc/apt/sources.list.d/ubuntu.sources <<'SRC'
Types: deb
URIs: http://archive.ubuntu.com/ubuntu/
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu/
Suites: noble-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
SRC
rm -f $CH/etc/apt/sources.list

# Never pull snaps: block snapd and the snap-stub firefox/thunderbird.
cat > $CH/etc/apt/preferences.d/no-snap.pref <<'PREF'
Package: snapd firefox thunderbird chromium-browser
Pin: release a=*
Pin-Priority: -10
PREF

# no daemons starting inside the chroot
printf '#!/bin/sh\nexit 101\n' > $CH/usr/sbin/policy-rc.d; chmod +x $CH/usr/sbin/policy-rc.d
echo halcyon > $CH/etc/hostname

export DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
chroot $CH apt-get update
chroot $CH apt-get -y full-upgrade
PKGS=$(grep -v '^\s*#' $HERE/config/packages.list | grep -v '^\s*$' | tr '\n' ' ')
chroot $CH apt-get install -y --no-install-recommends $PKGS
# Pull recommends of the desktop core only (gives a complete GNOME without bloat)
chroot $CH apt-get install -y gnome-shell gnome-control-center nautilus gdm3
chroot $CH locale-gen en_US.UTF-8
echo 'LANG=en_US.UTF-8' > $CH/etc/default/locale

# Save the two GRUB platform packages so the installer can pick the right one offline.
mkdir -p $CH/var/lib/halcyon/debs
chroot $CH bash -c 'cd /var/lib/halcyon/debs && apt-get download grub-pc grub-efi-amd64 grub-efi-amd64-unsigned 2>/dev/null || apt-get download grub-pc grub-efi-amd64'
echo "packages installed"
