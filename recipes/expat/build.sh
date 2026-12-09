PKG_CODE="SSTexpat"
VERSION="2.7.5"
URL="https://github.com/libexpat/libexpat/releases/download/R_2_7_5/expat-2.7.5.tar.gz"
SHA256="9931f9860d18e6cf72d183eb8f309bfb96196c00e1d40caa978e95bc9aa978b6"

build_expat() {
    banner "Building: expat ${VERSION}"
    local dest="${STAGING}/expat"
    rm -rf "$dest" "${WORK}/expat-${VERSION}"

    download "${URL}" "${SOURCES}/expat-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/expat-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/expat-${VERSION}.tar.gz"

    cd "${WORK}/expat-${VERSION}"
    # NOTE: previous workarounds for <stdint.h> and strtof are gone.
    # libsolcompat provides:
    #   - sysroot-overlay stdint.h
    #   - solcompat/stdlib_ext.h declares strtof, src/stdlib.c implements it
    # Adding new sed patches here would be a workaround — fix in
    # libsolcompat instead per project policy.

    std_cross_build expat "${WORK}/expat-${VERSION}" "$dest" \
        --disable-static \
        --without-docbook

    # Stage headers and libs for downstream (git needs expat)
    cp -rP "${dest}${PREFIX}/lib"/libexpat.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${dest}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${dest}${PREFIX}/lib/pkgconfig"/expat.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/expat"
}
