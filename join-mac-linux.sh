#!/bin/sh
cd "$(dirname "$0")"
cat halcyon-os-1.1-beta-amd64.iso.part* > halcyon-os-1.1-beta-amd64.iso
echo "Done: halcyon-os-1.1-beta-amd64.iso"
(sha256sum -c halcyon-os-1.1-beta-amd64.iso.sha256 2>/dev/null || shasum -a 256 -c halcyon-os-1.1-beta-amd64.iso.sha256)
