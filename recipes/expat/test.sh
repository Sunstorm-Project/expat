#!/bin/sh
# expat/test.sh — runs on the Solaris 7 VM after pkgadd of SSTexpat.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB=${SST_PREFIX}/lib/libexpat.so
HEADER=${SST_PREFIX}/include/expat.h
XMLWF=${SST_PREFIX}/bin/xmlwf

[ -f "$LIB"    ] || { echo "FAIL: $LIB not found"; exit 1; }
[ -f "$HEADER" ] || { echo "FAIL: $HEADER not found"; exit 1; }
file "$LIB" | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }

# xmlwf is expat's reference validation tool.
if [ -x "$XMLWF" ]; then
    file "$XMLWF" | grep -qi sparc \
        || { echo "FAIL: $XMLWF is not SPARC ELF"; exit 1; }

    tmp=/tmp/sst-expat-test.$$
    trap 'rm -f "$tmp.xml" "$tmp.bad.xml"' EXIT

    # Valid XML — xmlwf exits 0.
    cat > "$tmp.xml" <<'XML'
<?xml version="1.0"?>
<doc><item/><item/></doc>
XML
    $XMLWF "$tmp.xml" \
        || { echo "FAIL: xmlwf rejected valid XML"; exit 1; }

    # Invalid XML — xmlwf exits non-zero.
    cat > "$tmp.bad.xml" <<'XML'
<?xml version="1.0"?>
<doc><item><item/></doc>
XML
    if $XMLWF "$tmp.bad.xml" 2>/dev/null; then
        echo "FAIL: xmlwf accepted invalid XML"
        exit 1
    fi
fi

inspect() {
    if command -v nm >/dev/null 2>&1; then
        nm -D "$1" 2>/dev/null || nm "$1" 2>/dev/null
    elif [ -x ${SST_PREFIX}/bin/nm ]; then
        ${SST_PREFIX}/bin/nm "$1" 2>/dev/null
    else
        strings "$1"
    fi
}

for sym in XML_ParserCreate XML_Parse XML_ParserFree XML_SetElementHandler; do
    if ! inspect "$LIB" | grep -q "$sym"; then
        echo "FAIL: libexpat.so missing symbol $sym"
        exit 1
    fi
done

echo "PASS: expat library + xmlwf smoke test"
