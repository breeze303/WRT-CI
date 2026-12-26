#!/bin/bash
set -euo pipefail

# OpenWrt moved Rust helpers from feeds/packages/lang/rust into include/.
# Imported packages can retain the old paths, so update both package trees.
while IFS= read -r -d '' makefile; do
    if grep -Fq 'feeds/packages/lang/rust/rust-package.mk' "$makefile"; then
        sed -i 's/\$(RUST_ARCH_DEPENDS)/\$(RUST_PKG_DEPENDS)/g' "$makefile"
        source_dir=${makefile%/*}/src
        if [[ -f "$source_dir/Cargo.lock" && ! -d "$source_dir/vendor" ]] &&
            ! grep -q '^CARGO_PKG_ARGS' "$makefile"; then
            sed -i '/^include .*rust-package\.mk$/a CARGO_PKG_ARGS:=--locked' "$makefile"
        fi
    fi
    sed -i \
        -e 's|\$(TOPDIR)/feeds/packages/lang/rust/rust-package.mk|\$(TOPDIR)/include/rust-package.mk|g' \
        -e 's|\$(TOPDIR)/feeds/packages/lang/rust/rust-host-build.mk|\$(TOPDIR)/include/rust-host-build.mk|g' \
        -e 's|\$(TOPDIR)/feeds/packages/lang/rust/rust-values.mk|\$(TOPDIR)/include/rust-values.mk|g' \
        -e '/^PKG_BUILD_DEPENDS:=rust\/host$/d' \
        -e 's|^PKG_BUILD_DEPENDS:=rust/host[[:blank:]]\+|PKG_BUILD_DEPENDS:=|' \
        "$makefile"
done < <(find ./package ./feeds -type f -name Makefile -print0)
