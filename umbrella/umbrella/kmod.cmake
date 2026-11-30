#
# kmod.cmake  umbrella for Linux kernel module handling
# 20-Apr-2021  chuck@ece.cmu.edu
#

#
# config:
#  KMOD_REPO - url of git repository
#  KMOD_TAG  - tag to checkout of git
#  KMOD_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET kmod)

#
# depends
#
include (umbrella/meson)
include (umbrella/ninja)
include (umbrella/xz)
include (umbrella/zstd)

#
# umbrella option variables
#
umbrella_defineopt (KMOD_REPO
    "https://git.kernel.org/pub/scm/utils/kernel/kmod/kmod.git"
    STRING "KMOD GIT repository")
umbrella_defineopt (KMOD_TAG "master" STRING "KMOD GIT tag")
umbrella_defineopt (KMOD_TAR "kmod-${KMOD_TAG}.tar.gz"
    STRING "KMOD cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (KMOD_DOWNLOAD kmod ${KMOD_TAR}
                   GIT_REPOSITORY ${KMOD_REPO}
                   GIT_TAG ${KMOD_TAG})
umbrella_patchcheck (KMOD_PATCHCMD kmod)

#
# create kmod target.  kmod switched from autotools to meson.
#
ExternalProject_Add (kmod DEPENDS meson ninja xz zstd
    ${KMOD_DOWNLOAD} ${KMOD_PATCHCMD}
    CONFIGURE_COMMAND
        ${UMBRELLA_MESON_ENV} meson setup <BINARY_DIR> <SOURCE_DIR>
        --prefix=${CMAKE_INSTALL_PREFIX}
        --libdir=lib
        --buildtype=release
        -Dmanpages=false
        -Ddocs=false
        -Dmbedtls=disabled  # requires jsonschema and rust, skip for now
    BUILD_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR> install
    UPDATE_COMMAND "")

endif (NOT TARGET kmod)
