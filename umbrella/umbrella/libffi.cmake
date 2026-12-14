#
# libffi.cmake  umbrella for libffi foreign function interface lib
# 27-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  LIBFFI_REPO - url of git repository
#  LIBFFI_TAG  - tag to checkout of git
#  LIBFFI_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(libffi TRY)
umbrella_prebuilt_check(libffi FILE ffi.h)

if (NOT TARGET libffi)

#
# umbrella option variables
#
umbrella_defineopt (LIBFFI_REPO "https://github.com/libffi/libffi.git"
                    STRING "LIBFFI GIT repository")
umbrella_defineopt (LIBFFI_TAG "master" STRING "LIBFFI GIT tag")
umbrella_defineopt (LIBFFI_TAR "libffi-${LIBFFI_TAG}.tar.gz"
                    STRING "LIBFFI cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBFFI_DOWNLOAD libffi ${LIBFFI_TAR}
                   GIT_REPOSITORY ${LIBFFI_REPO}
                   GIT_TAG ${LIBFFI_TAG})
umbrella_patchcheck (LIBFFI_PATCHCMD libffi)

#
# create libffi target
#
ExternalProject_Add (libffi ${LIBFFI_DOWNLOAD} ${LIBFFI_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --libdir=${CMAKE_INSTALL_PREFIX}/lib
                      --disable-docs   # avoid makeinfo depend
                      --enable-shared
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (libffi prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET libffi)
