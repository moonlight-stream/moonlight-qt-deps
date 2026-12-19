#!/bin/bash
set -e

mkdir build
cd build
export CMAKE_PREFIX_PATH="$PWD/../../libusb/install"
cmake -DSDL_INSTALL_DOCS=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_HIDAPI_LIBUSB=ON -DSDL_HIDAPI_LIBUSB_SHARED=ON \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_DEPLOYMENT_TARGET=$MACOS_MIN \
      -DCMAKE_OSX_ARCHITECTURES='arm64;x86_64' -DCMAKE_OBJC_FLAGS="-DSDL_MAC_NO_SANDBOX=1" \
      -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
      ../../../SDL/
grep -q '#define HAVE_LIBUSB 1' include-config-release/build_config/SDL_build_config.h
grep -q '#define SDL_LIBUSB_DYNAMIC "libusb-1.0.dylib"' include-config-release/build_config/SDL_build_config.h
cmake --build . --config Release -v -j
cmake --install . --config Release --prefix ../install -v
cd ..

# Remove the version suffix from the dylib's internal name
install_name_tool -id @rpath/libSDL3.dylib install/lib/libSDL3.dylib