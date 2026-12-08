#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=https://raw.githubusercontent.com/anomalyco/opencode/refs/heads/dev/packages/desktop/icons/prod/128x128.png
export DEPLOY_OPENGL=1
export STARTUPWMCLASS=ai.opencode.desktop

# The app removes APPDIR from the environment of its sidecar server, then
# anylinux.so does not clean the environment of the shell the sidecar starts
# and host programs get the bundled libc through LD_LIBRARY_PATH
asar=./AppDir/bin/resources/app.asar
old='`APPIMAGE`,`APPDIR`,`ARGV0`,`OWD`'
new='`APPIMAGE`,`APPDI_`,`ARGV0`,`OWD`'
if [ "$(grep -a -o -F "$old" "$asar" | wc -l)" -ne 1 ]; then
	echo "Could not find the APPDIR removal in $asar, upstream changed it!"
	exit 1
fi
LC_ALL=C sed -i "s/$old/$new/" "$asar"
if ! grep -a -q -F "$new" "$asar"; then
	echo "Failed to patch $asar"
	exit 1
fi

# Deploy dependencies
quick-sharun ./AppDir/bin/*
echo 'OPENCODE_DISABLE_AUTOUPDATE=1' >> ./AppDir/.env
pacman -S --noconfirm adwaita-fonts

# Add AdwaitaSans font that OpenCode requests, as fallback can fail and show no text
mkdir -p ./AppDir/share/fonts/Adwaita
cp -v /usr/share/fonts/Adwaita/AdwaitaSans-Regular.ttf ./AppDir/share/fonts/Adwaita

# Turn AppDir into AppImage
quick-sharun --make-appimage
