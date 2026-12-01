#!/bin/sh
cd "$(dirname "$0")"
cat lantern-os-1.0-beta-amd64.iso.part* > lantern-os-1.0-beta-amd64.iso
echo "Done: lantern-os-1.0-beta-amd64.iso"
(sha256sum -c lantern-os-1.0-beta-amd64.iso.sha256 2>/dev/null || shasum -a 256 -c lantern-os-1.0-beta-amd64.iso.sha256)
