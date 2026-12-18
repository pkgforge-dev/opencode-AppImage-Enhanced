#!/bin/sh

set -eu

ARCH=$(uname -m)

# patchelf and base-devel come from the anylinux-setup-action
# pacman -Syu --noconfirm PACKAGESHERE

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Comment this out if you need an AUR package
# make-aur-package

echo "Getting binary..."
echo "---------------------------------------------------------------"
case "$ARCH" in
	x86_64)  farch=amd64;;
	aarch64) farch=arm64;;
esac
link=https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-$farch.deb
if ! wget --retry-connrefused --tries=30 "$link" -O /tmp/temp.deb 2>/tmp/download.log; then
	cat /tmp/download.log
	exit 1
fi
ar xvf /tmp/temp.deb
tar -xvf ./data.tar.xz -C /
rm -f ./*.xz /tmp/temp.deb

mv /usr/share/opencode/opencode-cli /usr/share/opencode/opencode-cli.version /usr/bin/
rm -rf /usr/share/opencode

awk -F'/' '/Location:/{print $(NF-1); exit}' /tmp/download.log > ~/version
