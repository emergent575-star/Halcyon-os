# Halcyon OS 1.1 Beta: ISO download

GitHub doesn't allow files over 100 MB in a repository, so the ISO is stored here in 22 pieces.

## Get the ISO
1. Click the green **Code** button → **Download ZIP** (on this `iso` branch), and unzip it.
2. Join the pieces:
   - **Windows:** double-click `JOIN-WINDOWS.bat`
   - **Mac / Linux:** run `sh join-mac-linux.sh`
3. You now have `halcyon-os-1.1-beta-amd64.iso` (about 2 GB).
   SHA-256: `5bca28e5ac9a11f784d85777a183e74c7a230f63d3df68713e55c086b30f56c4`

## Install
Flash the ISO to a USB stick (8 GB+) with **balenaEtcher** or **Rufus** (DD Image mode), boot from it,
choose **Try or Install Halcyon OS**, then click **Install** in the Welcome window.

The source code and build scripts are on the [main branch](https://github.com/emergent575-star/Halcyon-os/tree/main).
