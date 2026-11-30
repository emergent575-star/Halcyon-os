#!/bin/bash
# Applies Halcyon branding and configuration to the chroot.
set -euo pipefail
CH=${CH:-/build/chroot}
HERE=$(cd "$(dirname "$0")/.." && pwd)
export DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
ch() { chroot $CH "$@"; }
mountpoint -q $CH/proc    || mount -t proc proc $CH/proc
mountpoint -q $CH/sys     || mount -t sysfs sys $CH/sys
mountpoint -q $CH/dev     || mount --bind /dev $CH/dev
mountpoint -q $CH/dev/pts || mount --bind /dev/pts $CH/dev/pts
mountpoint -q $CH/run     || mount -t tmpfs tmpfs $CH/run
printf '#!/bin/sh\nexit 101\n' > $CH/usr/sbin/policy-rc.d; chmod +x $CH/usr/sbin/policy-rc.d

# Overlay files
cp -a $HERE/overlay/. $CH/

# OS identity (diverted so base-files upgrades don't overwrite it)
for f in /usr/lib/os-release /etc/lsb-release; do
  ch dpkg-divert --local --rename --add $f >/dev/null 2>&1 || true
done
install -m644 $HERE/overlay/usr/lib/halcyon/os-release $CH/usr/lib/os-release
install -m644 $HERE/overlay/usr/lib/halcyon/lsb-release $CH/etc/lsb-release
ln -sf ../usr/lib/os-release $CH/etc/os-release
echo "Halcyon OS 1.1 Beta \n \l" > $CH/etc/issue
echo "Halcyon OS 1.1 Beta" > $CH/etc/issue.net

# Plymouth boot splash: Ubuntu's spinner engine with Halcyon watermark
T=$CH/usr/share/plymouth/themes/halcyon
rm -rf $T; cp -a $CH/usr/share/plymouth/themes/spinner $T
mv $T/spinner.plymouth $T/halcyon.plymouth
sed -i -e '/^Name\[/d' -e 's/^Name=.*/Name=Halcyon/' -e 's|themes//*spinner|themes/halcyon|g' -e 's/^Font=.*/Font=Inter 12/' -e 's/^TitleFont=.*/TitleFont=Inter Light 30/' $T/halcyon.plymouth
convert_wm() { cp $HERE/assets/wordmark.png $T/watermark.png; }
convert_wm
ch update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth /usr/share/plymouth/themes/halcyon/halcyon.plymouth 200
ch update-alternatives --set default.plymouth /usr/share/plymouth/themes/halcyon/halcyon.plymouth

# GDM: Wayland, branding
sed -i 's/^#\?WaylandEnable=.*/WaylandEnable=true/' $CH/etc/gdm3/custom.conf || true
ch dconf update || true
ch glib-compile-schemas /usr/share/glib-2.0/schemas
ch gtk-update-icon-cache -f /usr/share/icons/hicolor || true

# Default GRUB settings for the installed system
sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"/' $CH/etc/default/grub 2>/dev/null || true

# zram instead of a big swap; enable useful services
ch systemctl enable NetworkManager bluetooth cups power-profiles-daemon fwupd-refresh.timer 2>/dev/null || true
ch systemctl set-default graphical.target

# Firewall on by default (deny incoming, allow outgoing)
sed -i 's/^ENABLED=.*/ENABLED=yes/' $CH/etc/ufw/ufw.conf || true

# Unattended security upgrades
cat > $CH/etc/apt/apt.conf.d/20auto-upgrades <<'X'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
X

# Never show Ubuntu's snap/pro advertising in apt
rm -f $CH/etc/apt/apt.conf.d/20apt-esm-hook.conf
ch apt-get -y purge snapd 2>/dev/null || true
rm -f $CH/etc/apt/apt.conf.d/20apt-esm-hook.conf $CH/etc/update-motd.d/*-esm-* $CH/etc/update-motd.d/*-advantage-* 2>/dev/null || true
sed -i 's/^NoDisplay=.*//; $a NoDisplay=true' $CH/usr/share/applications/software-properties-livepatch.desktop 2>/dev/null || true
ch apt-get -y autoremove --purge

# Rebuild initramfs with casper + plymouth theme
ch update-initramfs -u -k all

# Cleanup
ch apt-get clean
rm -f $CH/usr/sbin/policy-rc.d
rm -rf $CH/tmp/* $CH/var/tmp/* $CH/var/lib/apt/lists/*_Packages $CH/var/cache/apt/*.bin
: > $CH/etc/machine-id
rm -f $CH/var/lib/dbus/machine-id
rm -f $CH/etc/resolv.conf; ln -sf ../run/systemd/resolve/stub-resolv.conf $CH/etc/resolv.conf
find $CH/var/log -type f -exec truncate -s0 {} +
echo configured
