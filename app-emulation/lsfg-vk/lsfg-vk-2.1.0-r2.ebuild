# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake-multilib xdg

DESCRIPTION="Lossless Scaling Frame Generation on Linux via DXVK/Vulkan"
HOMEPAGE="https://lsfg-vk.dev https://git.lsfg-vk.dev/lsfg-vk"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://git.lsfg-vk.dev/lsfg-vk.git"
else
	SRC_URI="https://git.lsfg-vk.dev/lsfg-vk/snapshot/${P}.tar.xz"
	KEYWORDS="~amd64"
fi

# Project code CC-BY-NC-ND-4.0; bundled Vulkan headers Apache-2.0 / MIT, toml++ MIT
LICENSE="CC-BY-NC-ND-4.0 Apache-2.0 MIT"
SLOT="0"
IUSE="+cli +gui"
# NoDerivatives: no mirroring / redistributing binaries
RESTRICT="bindist mirror"

# Vulkan headers are bundled in thirdparty/, the HLSL shaders ship
# precompiled (dxc is only used by the manual lsfg-vk-shaders target).
# The layer itself is loaded by the Vulkan loader; the CLI dlopens it.
RDEPEND="
	media-libs/vulkan-loader[${MULTILIB_USEDEP}]
	gui? (
		dev-qt/qtbase:6[gui]
		dev-qt/qtdeclarative:6
	)
"
DEPEND="${RDEPEND}"

PATCHES=(
	# vkBasalt above lsfg-vk crashed in vkCreateDevice (null-instance GIPA query)
	"${FILESDIR}/${PN}-2.1.0-gipa-null-instance.patch"
	# ...then deadlocked in vkCreateSwapchainKHR (vkBasalt reloaded into the
	# private instance while holding its global mutex)
	"${FILESDIR}/${PN}-2.1.0-private-instance-no-implicit-layers.patch"
)

multilib_src_configure() {
	local mycmakeargs=(
		-DLSFGVK_MANAGED=ON
		# cmake/Version.cmake runs git; outside a git checkout it turns the
		# error code into the version ("128.r128.g128-dirty")
		-DCMAKE_DISABLE_FIND_PACKAGE_Git=ON
		-DLSFGVK_BUILD_LAYER=ON
		-DLSFGVK_INSTALL_LIBRARIES=OFF
	)
	if multilib_is_native_abi; then
		mycmakeargs+=(
			-DLSFGVK_BUILD_CLI=$(usex cli)
			-DLSFGVK_BUILD_UI=$(usex gui)
		)
	else
		# 32-bit layer only: VK_LAYER_LSFGVK_frame_generation_x86,
		# liblsfg-vk-layer.x86.so + VkLayer_LSFGVK_frame_generation.x86.json
		mycmakeargs+=(
			-DLSFGVK_BUILD_CLI=OFF
			-DLSFGVK_BUILD_UI=OFF
			-DLSFGVK_LAYER_MULTILIB_X86=ON
			-DLSFGVK_LAYER_LIBRARY_PATH=liblsfg-vk-layer.x86.so
		)
	fi
	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "lsfg-vk needs lsfg-vk.dll from Lossless Scaling on Steam: switch the game"
	elog "to its \"lsfg-vk\" branch. Configure with lsfg-vk-ui or"
	elog "~/.config/lsfg-vk/conf.toml; see https://lsfg-vk.dev/docs/"
	if use cli; then
		elog "Check the setup with: lsfg-vk-cli healthcheck"
	fi
}
