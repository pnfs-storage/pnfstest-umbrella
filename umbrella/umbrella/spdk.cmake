#
# spdk.cmake  umbrella for SPDK storage performance development kit
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  SPDK_REPO - url of git repository
#  SPDK_TAG  - tag to checkout of git
#  SPDK_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET spdk)

include (umbrella/isal)
include (umbrella/isal_crypto)
include (umbrella/libaio)
include (umbrella/libuuid)
include (umbrella/meson)
include (umbrella/ncurses)
include (umbrella/ninja)
include (umbrella/pyelftools)
include (umbrella/jinja2)
include (umbrella/pyyaml)
include (umbrella/tabulate)

#
# umbrella option variables
#
umbrella_defineopt (SPDK_REPO "https://github.com/spdk/spdk.git"
                    STRING "SPDK GIT repository")
umbrella_defineopt (SPDK_TAG "master" STRING "SPDK GIT tag")
umbrella_defineopt (SPDK_TAR "spdk-${SPDK_TAG}.tar.gz"
                    STRING "SPDK cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (SPDK_DOWNLOAD spdk ${SPDK_TAR}
                   GIT_REPOSITORY ${SPDK_REPO}
                   GIT_TAG ${SPDK_TAG})
umbrella_patchcheck (SPDK_PATCHCMD spdk)

#
# create spdk target.
#

#
# notes: 
#  - SPDK uses its own configure/make build system
#  - DPDK is included via git submodule and is built with spdk
#     - we pass LDFLAGS (with all our rpath config) down to DPDK's
#       meson build using SPDK's DPDK_LDFLAGS variable (gets plugged
#       in to -Dc_link_args).  this ensures that RPATH/RUNPATH
#       is set as expected in dpdk shared libs made by spdk.
#  - config currently targeted towards DAOS (general enough?)
#  - without-crypto: disables vbdev crypto block dev only
#  - disable Python pkg install (requires "uv" and thus rust)
#  - SPDK install strips our umbrella rpath using 'patchelf'
#    -> hack to disable this with a patchelf wrapper script
#

ExternalProject_Add (spdk
    DEPENDS isal isal_crypto libaio libuuid meson ncurses ninja pyyaml
        pyelftools jinja2 tabulate
    ${SPDK_DOWNLOAD} ${SPDK_PATCHCMD}
    BUILD_IN_SOURCE 1
    #
    # write no-op Makefile to disable Python pkg install to avoid uv/rust
    #
    CONFIGURE_COMMAND sh -c "printf 'all:\\ninstall:\\nuninstall:\\n' > <SOURCE_DIR>/python/Makefile"
    COMMAND ${UMBRELLA_MESON_ENV} <SOURCE_DIR>/configure
        --prefix=${CMAKE_INSTALL_PREFIX}
        --disable-tests
        --disable-unit-tests
        --without-vhost
        --without-rbd
        --without-iscsi-initiator
        --without-vtune
        --with-shared
        --without-nvme-cuse
        --without-crypto
        --with-isal=${CMAKE_INSTALL_PREFIX}
        --with-isal-crypto=${CMAKE_INSTALL_PREFIX}
    BUILD_COMMAND ${UMBRELLA_ENV} "${UMBRELLA_PKGCFGPATH}"
                  make
                  "DPDK_LDFLAGS=${UMBRELLA_LDFLAGS_VAL}"
                  "EXTRA_DPDK_CFLAGS=${UMBRELLA_CPPFLAGS_VAL}"
    #
    # make patchelf step a no-op.  we want our umbrella rpath!
    #
    INSTALL_COMMAND sh -c "mkdir -p <SOURCE_DIR>/patchelf-wrap && \
                           printf '#!/bin/sh\\nexit 0\\n' \
                             > <SOURCE_DIR>/patchelf-wrap/patchelf && \
                           chmod +x <SOURCE_DIR>/patchelf-wrap/patchelf"
    COMMAND env "PATH=<SOURCE_DIR>/patchelf-wrap:${UMBRELLA_BINPATH}:$ENV{PATH}"
                make install
    COMMAND ${CMAKE_COMMAND} -E copy_directory
                <SOURCE_DIR>/scripts
                ${CMAKE_INSTALL_PREFIX}/share/spdk/scripts
    COMMAND ${CMAKE_COMMAND} -E copy_directory
                <SOURCE_DIR>/include
                ${CMAKE_INSTALL_PREFIX}/share/spdk/include
    UPDATE_COMMAND "")

endif (NOT TARGET spdk)
