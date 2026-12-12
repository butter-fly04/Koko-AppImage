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

# Drop Qt WebEngine. It is only pulled in through
# koko -> purpose -> kaccounts-integration -> signon-ui, Koko never uses it,
# and signon-ui itself is not bundled, so the online-accounts share targets
# cannot work anyway. This saves roughly 200 MiB in the AppDir.
rm -rf ./AppDir/lib/qt6/qml/QtWebEngine \
	./AppDir/lib/qt6/qml/QtWebChannel \
	./AppDir/lib/qt6/qml/QtQuick3D \
	./AppDir/lib/qt6/qml/QtTest \
	./AppDir/lib/qt6/qml/Qt5Compat \
	./AppDir/share/qt6/translations/qtwebengine_locales
rm -f ./AppDir/share/qt6/resources/qtwebengine_*.pak \
	./AppDir/share/qt6/resources/v8_context_snapshot.bin \
	./AppDir/lib/libQt6WebEngine*.so* \
	./AppDir/lib/libQt6WebChannel*.so* \
	./AppDir/lib/libQt6Quick3D*.so* \
	./AppDir/lib/libQt6SpatialAudio*.so* \
	./AppDir/lib/libQt6Test.so* \
	./AppDir/lib/libQt6QuickTest.so*

# Koko only needs local files, trash and thumbnails. Drop the KIO workers
# for network shares, phones, help pages and archives, which also lets us
# remove their Samba/libimobiledevice/libssh dependency chain.
for worker in activities.so afc.so archive.so fish.so kio_ftp.so \
	kio_ghelp.so kio_help.so man.so mtp.so nfs.so sftp.so smb.so; do
	rm -f "./AppDir/lib/qt6/plugins/kf6/kio/$worker"
done
rm -f ./AppDir/lib/libsamba-*.so* ./AppDir/lib/libsamdb.so* \
	./AppDir/lib/libsmbclient.so* ./AppDir/lib/libsmbconf.so* \
	./AppDir/lib/libndr*.so* ./AppDir/lib/libdcerpc*.so* \
	./AppDir/lib/libldb.so* ./AppDir/lib/libtalloc.so* \
	./AppDir/lib/libtevent*.so* ./AppDir/lib/libwbclient.so* \
	./AppDir/lib/libimobiledevice*.so* ./AppDir/lib/libusbmuxd*.so* \
	./AppDir/lib/libplist*.so* ./AppDir/lib/libssh.so* \
	./AppDir/lib/libssh2.so* ./AppDir/lib/libgensec.so* \
	./AppDir/lib/libpdb.so* ./AppDir/lib/libcli*.so*

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
