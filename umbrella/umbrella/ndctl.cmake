#
# ndctl.cmake  umbrella for libnvdimm sub-system mgt library
# 19-Apr-2021  chuck@ece.cmu.edu
#

#
# config:
#  NDCTL_REPO - url of git repository
#  NDCTL_TAG  - tag to checkout of git
#  NDCTL_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET ndctl)

#
# depends
#
include (umbrella/iniparser)
include (umbrella/json-c)
include (umbrella/keyutils)
include (umbrella/kmod)
include (umbrella/libuuid)
include (umbrella/meson)
include (umbrella/ninja)

#
# umbrella option variables
#
umbrella_defineopt (NDCTL_REPO "https://github.com/pmem/ndctl.git"
                    STRING "NDCTL GIT repository")
umbrella_defineopt (NDCTL_TAG "main" STRING "NDCTL GIT tag")
umbrella_defineopt (NDCTL_TAR "ndctl-${NDCTL_TAG}.tar.gz"
                    STRING "NDCTL cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (NDCTL_DOWNLOAD ndctl ${NDCTL_TAR}
                   GIT_REPOSITORY ${NDCTL_REPO}
                   GIT_TAG ${NDCTL_TAG})
umbrella_patchcheck (NDCTL_PATCHCMD ndctl)

#
# create ndctl target.  ndctl switched from autotools to meson.
#
ExternalProject_Add (ndctl
    DEPENDS iniparser json-c keyutils kmod libuuid meson ninja
    ${NDCTL_DOWNLOAD} ${NDCTL_PATCHCMD}
    CONFIGURE_COMMAND
        ${UMBRELLA_MESON_ENV} meson setup <BINARY_DIR> <SOURCE_DIR>
        --prefix=${CMAKE_INSTALL_PREFIX}
        --libdir=lib
        --buildtype=release
        -Drootprefix=${CMAKE_INSTALL_PREFIX}
        -Ddocs=disabled
        -Dasciidoctor=disabled
        -Dbashcompletiondir=no
        -Dsysconfdir=${CMAKE_INSTALL_PREFIX}/etc
        -Dsystemd=disabled
        -Dlibtracefs=disabled
    BUILD_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR> install
    UPDATE_COMMAND "")

endif (NOT TARGET ndctl)
