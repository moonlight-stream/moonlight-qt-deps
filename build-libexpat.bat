set REPO_PATH=..\..\..\libexpat\expat

rem Set linker flags to produce PDB with Release build type
rem This is preferable to RelWithDebInfo. See https://gitlab.kitware.com/cmake/cmake/-/issues/20812
set CFLAGS=/O2 /DNDEBUG /Zi /Gy /GL
set CXXFLAGS=/O2 /DNDEBUG /Zi /Gy /GL
set LDFLAGS=/DEBUG:FULL /OPT:REF /OPT:ICF /LTCG

rem Enable security mitigations
set CFLAGS=%CFLAGS% /guard:cf /guard:ehcont
set CXXFLAGS=%CXXFLAGS% /guard:cf /guard:ehcont
set LDFLAGS=%LDFLAGS% /guard:cf /guard:ehcont
if /I "%1" NEQ "ARM64" (
    set LDFLAGS=%LDFLAGS% /CETCOMPAT
) else (
    set CFLAGS=%CFLAGS% /guard:signret
    set CXXFLAGS=%CXXFLAGS% /guard:signret
)

mkdir build_%1
cd build_%1 || exit /b 1
cmake %CMAKE_ARGS% -DEXPAT_SHARED_LIBS=ON -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_BUILD_EXAMPLES=OFF -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_DOCS=OFF -DEXPAT_BUILD_PKGCONFIG=OFF -A %2 %REPO_PATH% || exit /b 1
cmake --build . --config Release -v -j || exit /b 1
cmake --install . --prefix ..\install_%1 --config Release -v || exit /b 1
cd ..