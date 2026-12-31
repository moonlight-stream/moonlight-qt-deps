#!/bin/bash
set -e

GENERIC_BUILD_ARGS="--enable-pic --enable-lto --fatal-warnings --enable-shared --disable-static --disable-all --disable-autodetect --enable-dxva2 --enable-d3d11va --enable-d3d12va --enable-vulkan --enable-avcodec --enable-avformat --enable-swscale --enable-decoder=h264 --enable-decoder=hevc --enable-decoder=av1 --enable-hwaccel=h264_dxva2 --enable-hwaccel=hevc_dxva2 --enable-hwaccel=av1_dxva2 --enable-hwaccel=h264_d3d11va --enable-hwaccel=hevc_d3d11va --enable-hwaccel=av1_d3d11va --enable-hwaccel=h264_d3d11va2 --enable-hwaccel=hevc_d3d11va2 --enable-hwaccel=av1_d3d11va2 --enable-hwaccel=h264_d3d12va --enable-hwaccel=hevc_d3d12va --enable-hwaccel=av1_d3d12va --enable-libdav1d --enable-decoder=libdav1d --extra-cflags=-I$VULKAN_SDK\Include --enable-hwaccel=h264_vulkan --enable-hwaccel=hevc_vulkan --enable-hwaccel=av1_vulkan"

# Our MSYS command drops us in a random folder. Reorient ourselves based on this script directory.
SCRIPT=$(readlink -f $0)
SCRIPTPATH=`dirname $SCRIPT`
OUTDIR="$SCRIPTPATH/build/FFmpeg/build_$1"
cd $SCRIPTPATH/FFmpeg

# Apply our FFmpeg patches
git apply ../patches/ffmpeg_dxva_hevc_rext.patch
git apply ../patches/ffmpeg_dxva_h264_slices.patch

# Enable universal security mitigations
export CFLAGS="$CFLAGS -guard:cf -guard:ehcont"
export CXXFLAGS="$CXXFLAGS -guard:cf -guard:ehcont"
export LDFLAGS="$LDFLAGS -guard:cf -guard:ehcont"

if [ "$1" = "x64" ]; then
    # x64 uses nasm for assembly
    TARGET_BUILD_ARGS=(--arch=x86_64 --toolchain=msvc)

    # Enable x64-specific security mitigations
    export LDFLAGS="$LDFLAGS -cetcompat"
elif [ "$1" = "arm64" ]; then
    TARGET_BUILD_ARGS=(--arch=arm64 --toolchain=msvc --enable-cross-compile)

    # ARM64 uses gas-preprocessor.pl for assembly
    mkdir /tmp/gas
    wget https://raw.githubusercontent.com/FFmpeg/gas-preprocessor/master/gas-preprocessor.pl -O /tmp/gas/gas-preprocessor.pl
    export PATH=/tmp/gas:$PATH

    # Enable ARM64-specific security mitigations
    export CFLAGS="$CFLAGS -guard:signret"
    export CXXFLAGS="$CXXFLAGS -guard:signret"
fi

mkdir $OUTDIR
PKG_CONFIG_PATH="$OUTDIR/../../dav1d/install_$1/lib/pkgconfig" ./configure --prefix=$OUTDIR "${TARGET_BUILD_ARGS[@]}" $GENERIC_BUILD_ARGS
if [ $? -ne 0 ]; then
    cat ffbuild/config.log
    exit 1
fi
make V=1 -j$(nproc)
make install

# Grab the PDBs too (not installed by 'make install')
cp libavcodec/*.pdb $OUTDIR/bin
cp libavutil/*.pdb $OUTDIR/bin
cp libswscale/*.pdb $OUTDIR/bin

# This build was in-tree, so clean it up
git reset --hard
git clean -f -d -x
