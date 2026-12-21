# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.88.0"

inherit cargo git-r3

DESCRIPTION="Replacement libevdi for the DisplayLink daemon: apps drive the screens, no evdi/DRM"
HOMEPAGE="https://github.com/Havner/dlbridge"
EGIT_REPO_URI="https://github.com/Havner/dlbridge.git"

LICENSE="|| ( Apache-2.0 MIT )"
SLOT="0"

QA_FLAGS_IGNORED="usr/lib.*/dlbridge/libevdi.so.1"

src_unpack() {
	git-r3_src_unpack
	# cargo fetch runs in the current directory, which is ${WORKDIR} here
	pushd "${S}" > /dev/null || die
	cargo_live_src_unpack
	popd > /dev/null || die
}

src_compile() {
	cargo_src_compile -p evdi-shim
}

src_test() {
	cargo_src_test -p evdi-shim -p dlbridge-proto
}

src_install() {
	exeinto /usr/$(get_libdir)/dlbridge
	newexe "$(cargo_target_dir)"/libevdi.so libevdi.so.1
	dodoc README.md
	newdoc crates/evdi-shim/doc/README.md README.evdi-shim.md
}
