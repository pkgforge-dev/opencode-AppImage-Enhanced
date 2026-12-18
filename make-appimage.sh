#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export DESKTOP=/usr/share/applications/ai.opencode.desktop.desktop
export ICON=/usr/share/icons/hicolor/256x256/apps/opencode.png
export DEPLOY_OPENGL=1
export DEPLOY_VULKAN=1

# Deploy dependencies
quick-sharun /usr/bin/opencode /usr/bin/opencode-cli
echo 'OPENCODE_DISABLE_AUTOUPDATE=1' >> ./AppDir/.env
cp -v /usr/bin/opencode-cli.version ./AppDir/bin

cc -shared -fPIC -O2 -o ./AppDir/lib/sharun-preload/appdir-env.so appdir-env.c -ldl

# Turn AppDir into AppImage
quick-sharun --make-appimage
