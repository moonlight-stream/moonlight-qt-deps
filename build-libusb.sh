#!/bin/bash
set -e

mkdir build
cd build
cmake -DLIBUSB_BUILD_SHARED_LIBS=ON \
      -DLIBUSB_BUILD_EXAMPLES=OFF \
      -DLIBUSB_BUILD_TESTING=OFF \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$PWD/../install" \
      -DCMAKE_OSX_DEPLOYMENT_TARGET=$MACOS_MIN \
      -DCMAKE_OSX_ARCHITECTURES='arm64;x86_64' \
      -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
      ../../../libusb/
cmake --build . --config Release -v -j
cmake --install . --config Release -v
cd ..

# Remove the version suffix from the dylib's internal name
install_name_tool -id @rpath/libusb-1.0.dylib install/lib/libusb-1.0.dylib
