#
# libaio.cmake  umbrella for Linux-native async I/O library
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  LIBAIO_REPO - url of git repository
#  LIBAIO_TAG  - tag to checkout of git
#  LIBAIO_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_check (libaio FILE libaio.h)

if (NOT TARGET libaio)

#
# umbrella option variables
#
umbrella_defineopt (LIBAIO_REPO "https://pagure.io/libaio.git"
                    STRING "LIBAIO GIT repository")
umbrella_defineopt (LIBAIO_TAG "master" STRING "LIBAIO GIT tag")
umbrella_defineopt (LIBAIO_TAR "libaio-${LIBAIO_TAG}.tar.gz"
                    STRING "LIBAIO cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBAIO_DOWNLOAD libaio ${LIBAIO_TAR}
                   GIT_REPOSITORY ${LIBAIO_REPO}
                   GIT_TAG ${LIBAIO_TAG})
umbrella_patchcheck (LIBAIO_PATCHCMD libaio)

#
# create libaio target.
#
ExternalProject_Add (libaio ${LIBAIO_DOWNLOAD} ${LIBAIO_PATCHCMD}
    BUILD_IN_SOURCE 1
    CONFIGURE_COMMAND ""
    BUILD_COMMAND make
    INSTALL_COMMAND make "prefix=${CMAKE_INSTALL_PREFIX}" install
    UPDATE_COMMAND "")

endif (NOT TARGET libaio)
