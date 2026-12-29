# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3 udev xdg

DESCRIPTION="Modernized fork of Linuxtrack headtracking software (havner's branch)"
HOMEPAGE="https://github.com/Havner/linuxtrack-Qt6-Wayland"
EGIT_REPO_URI="https://github.com/Havner/linuxtrack-Qt6-Wayland.git"
EGIT_BRANCH="improvements"

LICENSE="MIT"
SLOT="0"
IUSE="+winebridge"

# glib: ltr_hotkeyd's Wayland backend (GlobalShortcuts portal over gio).
# qttools[assistant]: Qt6::Help for the GUI's help viewer.
RDEPEND="
	dev-cpp/nlohmann_json
	dev-libs/glib:2
	dev-libs/libusb:1
	dev-libs/mxml
	dev-qt/qtbase:6[gui,network,opengl,widgets]
	dev-qt/qttools:6[assistant]
	media-libs/liblo
	media-libs/opencv:=
	virtual/opengl
	x11-libs/libX11
	winebridge? ( virtual/wine )
"
DEPEND="${RDEPEND}"
# patchelf: fixing the Wine bridge rpaths in src_install.
# mingw64-toolchain[abi_x86_32]: i686-w64-mingw32-gcc builds the Wine hotkey
# tool ltr_wine_hotkeys.exe (a PE exe started by the UDP bridge DLL).
BDEPEND="
	dev-util/patchelf
	virtual/pkgconfig
	winebridge? ( dev-util/mingw64-toolchain[abi_x86_32] )
"

src_configure() {
	local mycmakeargs=(
		-DBUILD_WINE_BRIDGE=$(usex winebridge)
		# Needs ONNX Runtime, not packaged here; don't pick it up automagically.
		-DBUILD_NEURALNET_TRACKER=OFF
		-DLINUXTRACK_SYSTEM_UDEV_RULES_DIR="$(get_udevdir)/rules.d"
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install

	if use winebridge; then
		# These get DT_RUNPATH '-Wl:/usr/lib' otherwise.
		local f
		for f in NPClient64.dll.so NPClient64UDP.dll.so Tester64.exe.so; do
			if [[ -e ${ED}/usr/lib/linuxtrack/${f} ]]; then
				patchelf --set-rpath '$ORIGIN' "${ED}/usr/lib/linuxtrack/${f}" \
					|| die "Could not fix rpath of ${f}"
			fi
		done
	fi

	# CMakeLists.txt hard-codes /usr/share/doc/linuxtrack
	if [[ -d ${ED}/usr/share/doc/linuxtrack ]]; then
		mv "${ED}/usr/share/doc/linuxtrack" "${ED}/usr/share/doc/${PF}" || die
	fi
}

pkg_postinst() {
	xdg_pkg_postinst
	udev_reload
}

pkg_postrm() {
	xdg_pkg_postrm
	udev_reload
}
