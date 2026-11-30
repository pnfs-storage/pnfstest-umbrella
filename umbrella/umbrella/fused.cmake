#
# fused.cmake  umbrella for DAOS fork of libfuse
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  FUSED_REPO - url of git repository
#  FUSED_TAG  - tag to checkout of git
#  FUSED_TAR  - cache tar file name (default should be ok)
#
# note: fused is the DAOS project's fork of libfuse.  it installs as
# "libfused" (not "libfuse3") so it can coexist with upstream libfuse.
# projects requiring DAOS's dfuse should use this rather than fuse.cmake.
#

umbrella_prebuilt_default (fused TRY)
umbrella_prebuilt_check (fused FILE fused/fuse.h)

if (NOT TARGET fused)

#
# depends
#
include (umbrella/liburing)
include (umbrella/libnuma)
include (umbrella/meson)
include (umbrella/ninja)

#
# umbrella option variables
#
umbrella_defineopt (FUSED_REPO "https://github.com/daos-stack/fused.git"
                    STRING "FUSED GIT repository")
umbrella_defineopt (FUSED_TAG "master" STRING "FUSED GIT tag")
umbrella_defineopt (FUSED_TAR "fused-${FUSED_TAG}.tar.gz"
                    STRING "FUSED cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (FUSED_DOWNLOAD fused ${FUSED_TAR}
                   GIT_REPOSITORY ${FUSED_REPO}
                   GIT_TAG ${FUSED_TAG})
umbrella_patchcheck (FUSED_PATCHCMD fused)

#
# create fused target.
# -Dutils=false: skip mount/unmount helper programs (need setuid root).
# -Dexamples=false: skip example filesystem programs.
# -Dtests=false: skip test suite.
# liburing and libnuma are picked up automatically via PKG_CONFIG_PATH.
#
ExternalProject_Add (fused DEPENDS liburing libnuma meson ninja
    ${FUSED_DOWNLOAD} ${FUSED_PATCHCMD}
    CONFIGURE_COMMAND
        ${UMBRELLA_MESON_ENV} meson setup <BINARY_DIR> <SOURCE_DIR>
        --prefix=${CMAKE_INSTALL_PREFIX}
        --libdir=lib
        --buildtype=release
        -Dutils=false
        -Dexamples=false
        -Dtests=false
    BUILD_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR> install
    UPDATE_COMMAND "")

endif (NOT TARGET fused)
