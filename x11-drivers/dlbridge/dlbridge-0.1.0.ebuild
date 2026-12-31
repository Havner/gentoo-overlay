# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	anstream@1.0.1
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anstyle@1.0.15
	bitflags@2.13.2
	block2@0.6.2
	bytemuck@1.25.2
	bytemuck_derive@1.12.1
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	colorchoice@1.0.6
	ctrlc@3.5.4
	dispatch2@0.3.1
	drm-ffi@0.9.1
	drm-fourcc@2.2.0
	drm-sys@0.8.1
	drm@0.15.0
	errno@0.3.15
	heck@0.5.0
	is_terminal_polyfill@1.70.2
	libc@0.2.191
	linux-raw-sys@0.12.1
	linux-raw-sys@0.9.4
	nix@0.32.0
	objc2-encode@4.1.0
	objc2@0.6.5
	once_cell_polyfill@1.70.2
	proc-macro2@1.0.107
	quote@1.0.47
	rustix@1.1.6
	strsim@0.11.1
	syn@3.0.10
	thiserror-impl@2.0.21
	thiserror@2.0.21
	unicode-ident@1.0.27
	utf8parse@0.2.2
	windows-link@0.101.0
	windows-link@0.2.1
	windows-sys@0.101.0
	windows-sys@0.61.2
"

RUST_MIN_VER="1.88.0"

inherit cargo

DESCRIPTION="Replacement libevdi for the DisplayLink daemon: apps drive the screens, no evdi/DRM"
HOMEPAGE="https://github.com/Havner/dlbridge"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/Havner/dlbridge.git"
else
	SRC_URI="
		https://github.com/Havner/dlbridge/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
		${CARGO_CRATE_URIS}
	"
	KEYWORDS="~amd64"
fi

# The installed library links only libc (MIT or Apache-2.0) besides its own crates
LICENSE="|| ( Apache-2.0 MIT )"
SLOT="0"

QA_FLAGS_IGNORED="usr/lib.*/dlbridge/libevdi.so.1"

src_unpack() {
	if [[ ${PV} == 9999 ]]; then
		git-r3_src_unpack
		# cargo fetch runs in the current directory, which is ${WORKDIR} here
		pushd "${S}" > /dev/null || die
		cargo_live_src_unpack
		popd > /dev/null || die
	else
		cargo_src_unpack
	fi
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
