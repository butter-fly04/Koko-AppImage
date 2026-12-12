#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	breeze                  \
	breeze-icons            \
	exiv2                   \
	ffmpegthumbs            \
	kcolorscheme            \
	kconfig                 \
	kcoreaddons             \
	kcrash                  \
	kdbusaddons             \
	kdeclarative            \
	kfilemetadata           \
	kguiaddons              \
	ki18n                   \
	kiconthemes             \
	kimageformats           \
	kio                     \
	kio-extras              \
	kirigami                \
	kirigami-addons         \
	kirigami-app-components \
	knotifications          \
	koko                    \
	kquickimageeditor       \
	kstatusnotifieritem     \
	ksvg                    \
	kvantum                 \
	kwindowsystem           \
	lxqt-qtplugin           \
	purpose                 \
	qqc2-desktop-style      \
	qt6ct                   \
	qt6-declarative         \
	qt6-imageformats        \
	qt6-multimedia          \
	qt6-multimedia-ffmpeg   \
	qt6-positioning         \
	qt6-svg

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano kiconthemes-mini
