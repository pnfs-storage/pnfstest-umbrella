#
# fuse.cmake  umbrella for FUSE (Filesystem in Userspace) library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  FUSE_REPO - url of git repository
#  FUSE_TAG  - tag to checkout of git
#  FUSE_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (fuse TRY)
umbrella_prebuilt_check (fuse FILE fuse3/fuse.h)

if (NOT TARGET fuse)

#
# depends
#
include (umbrella/meson)
include (umbrella/ninja)

#
# umbrella option variables
#
umbrella_defineopt (FUSE_REPO "https://github.com/libfuse/libfuse.git"
                    STRING "FUSE GIT repository")
umbrella_defineopt (FUSE_TAG "master" STRING "FUSE GIT tag")
umbrella_defineopt (FUSE_TAR "fuse-${FUSE_TAG}.tar.gz"
                    STRING "FUSE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (FUSE_DOWNLOAD fuse ${FUSE_TAR}
                   GIT_REPOSITORY ${FUSE_REPO}
                   GIT_TAG ${FUSE_TAG})
umbrella_patchcheck (FUSE_PATCHCMD fuse)

#
# create fuse target.  libfuse uses meson/ninja.
# -Dutils=false: skip mount/unmount helper programs (need setuid root).
# -Dexamples=false: skip example filesystem programs.
# -Dtests=false: skip test suite.
#
ExternalProject_Add (fuse DEPENDS meson ninja
    ${FUSE_DOWNLOAD} ${FUSE_PATCHCMD}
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

endif (NOT TARGET fuse)
