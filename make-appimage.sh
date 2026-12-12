#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q koko | awk '{print $2; exit}')
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/org.kde.koko.svg
export DESKTOP=/usr/share/applications/org.kde.koko.desktop
export DEPLOY_KF=1

# KIO thumbnailers used by Koko's preview jobs. Deploying only the image,
# JPEG, SVG and video thumbnailers keeps the AppImage reasonably small.
THUMBNAILERS=""
for thumbnailer in \
	/usr/lib/qt6/plugins/kf6/thumbcreator/imagethumbnail.so \
	/usr/lib/qt6/plugins/kf6/thumbcreator/jpegthumbnail.so \
	/usr/lib/qt6/plugins/kf6/thumbcreator/svgthumbnail.so \
	/usr/lib/qt6/plugins/kf6/thumbcreator/ffmpegthumbs.so; do
	if [ -f "$thumbnailer" ]; then
		THUMBNAILERS="$THUMBNAILERS $thumbnailer"
	fi
done

# Deploy dependencies
# shellcheck disable=SC2086
quick-sharun \
	/usr/bin/koko   \
	/usr/share/koko \
	$THUMBNAILERS

# Koko's notification definitions (non-executable, so copy them manually)
mkdir -p ./AppDir/share/knotifications6
cp -v /usr/share/knotifications6/koko.notifyrc ./AppDir/share/knotifications6/

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
