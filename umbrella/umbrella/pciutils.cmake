#
# pciutils.cmake  umbrella for PCI utilities library (libpci)
# 14-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PCIUTILS_REPO - url of git repository
#  PCIUTILS_TAG  - tag to checkout of git
#  PCIUTILS_TAR  - cache tar file name (default should be ok)
#
# note: pciutils uses a plain Makefile (no autoconf/cmake).
# we build with SHARED=yes to get libpci.so and ZLIB=yes to
# compress the pci.ids database.  DNS=no disables the pci.ids
# network update feature.
#

umbrella_prebuilt_default (pciutils TRY)
umbrella_prebuilt_check (pciutils FILE pci/pci.h)

include (umbrella/zlib)

if (NOT TARGET pciutils)

#
# umbrella option variables
#
umbrella_defineopt (PCIUTILS_REPO "https://github.com/pciutils/pciutils.git"
                    STRING "PCIUTILS GIT repository")
umbrella_defineopt (PCIUTILS_TAG "master" STRING "PCIUTILS GIT tag")
umbrella_defineopt (PCIUTILS_TAR "pciutils-${PCIUTILS_TAG}.tar.gz"
                    STRING "PCIUTILS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PCIUTILS_DOWNLOAD pciutils ${PCIUTILS_TAR}
                   GIT_REPOSITORY ${PCIUTILS_REPO}
                   GIT_TAG ${PCIUTILS_TAG})
umbrella_patchcheck (PCIUTILS_PATCHCMD pciutils)

#
# create pciutils target.
#
ExternalProject_Add (pciutils ${PCIUTILS_DOWNLOAD} ${PCIUTILS_PATCHCMD}
    DEPENDS zlib
    BUILD_IN_SOURCE 1
    CONFIGURE_COMMAND ""
    BUILD_COMMAND make
        ${UMBRELLA_COMP}
        ${UMBRELLA_CPPFLAGS}
        ${UMBRELLA_LDFLAGS}
        "PREFIX=${CMAKE_INSTALL_PREFIX}"
        "LIBDIR=${CMAKE_INSTALL_PREFIX}/lib"
        SHARED=yes
        ZLIB=yes
        DNS=no
    INSTALL_COMMAND make
        ${UMBRELLA_COMP}
        ${UMBRELLA_CPPFLAGS}
        ${UMBRELLA_LDFLAGS}
        "PREFIX=${CMAKE_INSTALL_PREFIX}"
        "LIBDIR=${CMAKE_INSTALL_PREFIX}/lib"
        SHARED=yes
        ZLIB=yes
        DNS=no
        install install-lib
    UPDATE_COMMAND "")

endif (NOT TARGET pciutils)
