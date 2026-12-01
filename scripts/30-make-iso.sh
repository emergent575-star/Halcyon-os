#!/bin/bash
# Builds the hybrid BIOS/UEFI (Secure Boot capable) ISO from the chroot.
set -euo pipefail
CH=${CH:-/build/lantern/chroot}
OUT=${OUT:-/build/lantern/out}
HERE=$(cd "$(dirname "$0")/.." && pwd)
ISO=/build/lantern/isotree
VER=1.0-beta
LABEL="Lantern OS 1.0 Beta amd64"
mkdir -p $OUT

for m in dev/pts dev proc sys run; do umount -l $CH/$m 2>/dev/null || true; done

rm -rf $ISO; mkdir -p $ISO/{casper,boot/grub,EFI/boot,.disk}
K=$(ls $CH/boot/vmlinuz-* | sort -V | tail -1); KV=${K##*/vmlinuz-}
cp $K $ISO/casper/vmlinuz
cp $CH/boot/initrd.img-$KV $ISO/casper/initrd

chroot $CH dpkg-query -W --showformat='${Package} ${Version}\n' > $ISO/casper/filesystem.manifest
grep -E '^(casper|calamares|ubiquity|live-)' $ISO/casper/filesystem.manifest | cut -d' ' -f1 > $ISO/casper/filesystem.manifest-remove || true
du -sx --block-size=1 $CH | cut -f1 > $ISO/casper/filesystem.size
mksquashfs $CH $ISO/casper/filesystem.squashfs -noappend -comp xz -Xbcj x86 -b 1M -wildcards -e 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*'

echo "$LABEL - Release amd64 ($(date +%Y%m%d))" > $ISO/.disk/info
echo "full_cd/single" > $ISO/.disk/cd_type
touch $ISO/ubuntu   # marker some tools look for

# GRUB config + theme
cp $HERE/iso/grub/grub.cfg $ISO/boot/grub/grub.cfg
cp -a $HERE/iso/grub/themes $ISO/boot/grub/
cp /usr/share/grub/unicode.pf2 $ISO/boot/grub/unicode.pf2 2>/dev/null || cp $CH/usr/share/grub/unicode.pf2 $ISO/boot/grub/
mkdir -p $ISO/boot/grub/fonts; cp $ISO/boot/grub/unicode.pf2 $ISO/boot/grub/fonts/

# --- BIOS ---
cp -a $CH/usr/lib/grub/i386-pc $ISO/boot/grub/
grub-mkimage -d $CH/usr/lib/grub/i386-pc -O i386-pc-eltorito -p /boot/grub -o $ISO/boot/grub/i386-pc/eltorito.img \
   biosdisk iso9660 part_msdos part_gpt fat ext2 normal search search_fs_file search_label configfile linux gzio all_video gfxterm png font
# --- UEFI (Secure Boot via Ubuntu's signed shim + grub) ---
cp $CH/usr/lib/shim/shimx64.efi.signed.latest $ISO/EFI/boot/bootx64.efi 2>/dev/null || cp $CH/usr/lib/shim/shimx64.efi.signed $ISO/EFI/boot/bootx64.efi
cp $CH/usr/lib/shim/mmx64.efi $ISO/EFI/boot/mmx64.efi
cp $CH/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed $ISO/EFI/boot/grubx64.efi
cp -a $CH/usr/lib/grub/x86_64-efi $ISO/boot/grub/
EFIIMG=/build/lantern/efi.img; rm -f $EFIIMG
mkfs.msdos -C $EFIIMG 10240 >/dev/null
mmd -i $EFIIMG ::/EFI ::/EFI/boot
mcopy -i $EFIIMG $ISO/EFI/boot/bootx64.efi $ISO/EFI/boot/grubx64.efi $ISO/EFI/boot/mmx64.efi ::/EFI/boot/

(cd $ISO && find . -type f ! -name md5sum.txt ! -path './boot/grub/*' -print0 | xargs -0 md5sum > md5sum.txt)

xorriso -as mkisofs -r -V "Lantern 1.0 Beta amd64" -o $OUT/lantern-os-$VER-amd64.iso \
  -J -joliet-long -l -iso-level 3 \
  --grub2-mbr $CH/usr/lib/grub/i386-pc/boot_hybrid.img \
  -partition_offset 16 --mbr-force-bootable \
  -append_partition 2 0xef $EFIIMG -appended_part_as_gpt \
  -c /boot.catalog \
  -b /boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  -eltorito-alt-boot -e '--interval:appended_partition_2:all::' -no-emul-boot \
  $ISO
(cd $OUT && sha256sum lantern-os-$VER-amd64.iso > lantern-os-$VER-amd64.iso.sha256)
ls -lh $OUT
