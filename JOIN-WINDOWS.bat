@echo off
echo Joining Lantern OS 1.0 Beta ISO...
copy /b lantern-os-1.0-beta-amd64.iso.part* lantern-os-1.0-beta-amd64.iso >nul
echo Done: lantern-os-1.0-beta-amd64.iso
echo Checking SHA-256 (should match lantern-os-1.0-beta-amd64.iso.sha256):
certutil -hashfile lantern-os-1.0-beta-amd64.iso SHA256
pause
