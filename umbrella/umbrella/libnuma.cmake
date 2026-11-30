#
# libnuma.cmake  umbrella for NUMA policy library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  LIBNUMA_REPO - url of git repository
#  LIBNUMA_TAG  - tag to checkout of git
#  LIBNUMA_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (libnuma TRY)
umbrella_prebuilt_check (libnuma FILE numa.h)

if (NOT TARGET libnuma)

#
# umbrella option variables
#
umbrella_defineopt (LIBNUMA_REPO "https://github.com/numactl/numactl.git"
                    STRING "LIBNUMA GIT repository")
umbrella_defineopt (LIBNUMA_TAG "master" STRING "LIBNUMA GIT tag")
umbrella_defineopt (LIBNUMA_TAR "libnuma-${LIBNUMA_TAG}.tar.gz"
                    STRING "LIBNUMA cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBNUMA_DOWNLOAD libnuma ${LIBNUMA_TAR}
                   GIT_REPOSITORY ${LIBNUMA_REPO}
                   GIT_TAG ${LIBNUMA_TAG})
umbrella_patchcheck (LIBNUMA_PATCHCMD libnuma)

#
# create libnuma target.
#
ExternalProject_Add (libnuma ${LIBNUMA_DOWNLOAD} ${LIBNUMA_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (libnuma prepare
    COMMAND autoreconf -if <SOURCE_DIR>
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET libnuma)
