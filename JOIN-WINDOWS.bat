@echo off
echo Joining Halcyon OS 1.1 Beta ISO...
copy /b halcyon-os-1.1-beta-amd64.iso.part* halcyon-os-1.1-beta-amd64.iso >nul
echo Done: halcyon-os-1.1-beta-amd64.iso
echo Checking SHA-256 (should match halcyon-os-1.1-beta-amd64.iso.sha256):
certutil -hashfile halcyon-os-1.1-beta-amd64.iso SHA256
pause
