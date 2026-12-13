#!/bin/bash

set -ouex pipefail

dnf -y install git cmake extra-cmake-modules gettext

## packages

dnf -y copr enable scottames/ghostty
dnf -y copr enable infinality/kwin-effects-better-blur-dx

dnf -y install \
  adw-gtk3-theme \
  ghostty \
  kwin-effects-better-blur-dx \
  papirus-icon-theme \
  python3 \
  xdg-native-messaging-proxy

dnf -y remove \
  konsole

dnf -y copr disable infinality/kwin-effects-better-blur-dx
dnf -y copr disable scottames/ghostty

# renovate: datasource=github-tags depName=SeniorMatt/kiri versioning=loose
kiri_version=1.5

cd /tmp
curl -fL -o /tmp/kiri.tar.gz https://github.com/SeniorMatt/kiri/releases/download/v"$kiri_version/kiri_${kiri_version/"."/"_"}".tar.gz
tar xzf /tmp/kiri.tar.gz
cd /tmp/kiri_"${kiri_version/"."/"_"}"

dnf -y install \
  gcc-c++ make \
  kwin-devel kdecoration-devel kf6-kconfig-devel kf6-kconfigwidgets-devel \
  kf6-kcmutils-devel kf6-kcoreaddons-devel kf6-kglobalaccel-devel kf6-ki18n-devel \
  kf6-kxmlgui-devel kf6-kpackage libepoxy-devel libdrm-devel vulkan-headers \
  qt6-qtbase-devel qt6-qttools-devel

cmake -S effect-cpp -B /tmp/kiri-build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build /tmp/kiri-build -j"$(nproc)"
cmake --install /tmp/kiri-build

mkdir -p /usr/share/kwin/scripts/kiri
cp -a package/. /usr/share/kwin/scripts/kiri/

install -m 755 kiri-mode /usr/bin/kiri-mode
install -m 755 niri2kiri.py /usr/bin/niri2kiri
install -m 644 man/kiri-mode.1 man/niri2kiri.1 /usr/share/man/man1/
cp -a locale/. /usr/share/locale/

dnf -y remove \
  kwin-devel kdecoration-devel kf6-kconfig-devel kf6-kconfigwidgets-devel \
  kf6-kcmutils-devel kf6-kcoreaddons-devel kf6-kglobalaccel-devel kf6-ki18n-devel \
  kf6-kxmlgui-devel libepoxy-devel libdrm-devel qt6-qtbase-devel qt6-qttools-devel

## plasmoids

# plasma-panel-colorizer

# renovate: datasource=github-tags depName=luisbocanegra/plasma-panel-colorizer versioning=loose
panel_colorizer_version=8.0.0
panel_colorizer_plasmoid=plasmoid-panel-colorizer-v$panel_colorizer_version.plasmoid

cd /tmp
curl -fL -o /tmp/pc.plasmoid https://github.com/luisbocanegra/plasma-panel-colorizer/releases/download/v"$panel_colorizer_version/$panel_colorizer_plasmoid"
unzip /tmp/pc.plasmoid -d /tmp/pc
mkdir -p "/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer"
mv /tmp/pc/* "/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer"

# plasma-panel-spacer-extended

# renovate: datasource=github-tags depName=luisbocanegra/plasma-panel-spacer-extended versioning=loose
panelspacer_extended_version=1.16.0
panelspacer_extended_plasmoid=plasmoid-spacer-extended-v$panelspacer_extended_version.plasmoid

cd /tmp
curl -fL -o /tmp/ps.plasmoid https://github.com/luisbocanegra/plasma-panel-spacer-extended/releases/download/v"$panelspacer_extended_version/$panelspacer_extended_plasmoid"
unzip /tmp/ps.plasmoid -d /tmp/ps
mkdir -p "/usr/share/plasma/plasmoids/luisbocanegra.panelspacer.extended"
mv /tmp/ps/* "/usr/share/plasma/plasmoids/luisbocanegra.panelspacer.extended"
