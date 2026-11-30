#
# liburing.cmake  umbrella for Linux io_uring library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  LIBURING_REPO - url of git repository
#  LIBURING_TAG  - tag to checkout of git
#  LIBURING_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (liburing TRY)
umbrella_prebuilt_check (liburing FILE liburing.h)

if (NOT TARGET liburing)

#
# umbrella option variables
#
umbrella_defineopt (LIBURING_REPO "https://github.com/axboe/liburing.git"
                    STRING "LIBURING GIT repository")
umbrella_defineopt (LIBURING_TAG "master" STRING "LIBURING GIT tag")
umbrella_defineopt (LIBURING_TAR "liburing-${LIBURING_TAG}.tar.gz"
                    STRING "LIBURING cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBURING_DOWNLOAD liburing ${LIBURING_TAR}
                   GIT_REPOSITORY ${LIBURING_REPO}
                   GIT_TAG ${LIBURING_TAG})
umbrella_patchcheck (LIBURING_PATCHCMD liburing)

#
# create liburing target.
# liburing uses a hand-rolled configure script (not autotools).
# --prefix: installation prefix.
# --libdir: install libs to lib/ not lib64/ on multiarch systems.
#
ExternalProject_Add (liburing ${LIBURING_DOWNLOAD} ${LIBURING_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --libdir=${CMAKE_INSTALL_PREFIX}/lib
    UPDATE_COMMAND "")

endif (NOT TARGET liburing)
