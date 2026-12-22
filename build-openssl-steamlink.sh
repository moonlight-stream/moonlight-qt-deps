#!/bin/bash
set -e

source "$STEAMLINK_SDK_PATH/setenv.sh"

# OpenSSL's Configure prepends CROSS_COMPILE to CC/CXX/AR/RANLIB even when
# those variables already include the toolchain prefix from setenv.sh.
# Ensure AR/RANLIB are prefixed if needed, then clear CROSS_COMPILE if CC is
# already prefixed to avoid double-prefixing.
CROSS_PREFIX="${CROSS_COMPILE:-$CROSS}"
if [ -n "$CC" ] && [ -n "$CROSS_PREFIX" ]; then
    export AR="${AR:-${CROSS_PREFIX}ar}"
    export RANLIB="${RANLIB:-${CROSS_PREFIX}ranlib}"
    if [[ "$CC" == *"${CROSS_PREFIX}"* ]]; then
        unset CROSS_COMPILE
    fi
fi

INSTALLPREFIX="$PWD/build/openssl"
mkdir -p "$INSTALLPREFIX"

pushd openssl

# Build static OpenSSL libraries for Steam Link (ARMv7)
./Configure \
    --prefix=/usr \
    --openssldir=/etc/ssl \
    --libdir=lib \
    linux-armv4 \
    -O3 \
    -fPIC \
    no-shared \
    no-tests \
    no-engine \
    no-apps \
    no-legacy \
    no-dso

make -j"$(nproc)"
make DESTDIR="$INSTALLPREFIX" install_sw

# Clean up in-tree build
git reset --hard
git clean -f -d -x
popd
