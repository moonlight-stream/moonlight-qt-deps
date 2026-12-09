#!/bin/bash
set -e

mkdir build
cd build
cmake -DEXPAT_SHARED_LIBS=ON \
      -DEXPAT_BUILD_TOOLS=OFF \
      -DEXPAT_BUILD_EXAMPLES=OFF \
      -DEXPAT_BUILD_TESTS=OFF \
      -DEXPAT_BUILD_DOCS=OFF \
      -DEXPAT_BUILD_PKGCONFIG=OFF \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_OSX_DEPLOYMENT_TARGET=$MACOS_MIN \
      -DCMAKE_OSX_ARCHITECTURES='arm64;x86_64' \
      -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
      ../../../libexpat/expat/
cmake --build . --config Release -v -j
cmake --install . --config Release --prefix ../install -v
cd ..

# Remove the version suffix from the dylib's internal name
install_name_tool -id @rpath/libexpat.dylib install/lib/libexpat.dylib