#
# isal.cmake  umbrella for Intel Intelligent Storage Acceleration Library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  ISAL_REPO - url of git repository
#  ISAL_TAG  - tag to checkout of git
#  ISAL_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (isal TRY)
umbrella_prebuilt_check (isal FILE isa-l.h)

if (NOT TARGET isal)

#
# depends
#
include (umbrella/nasm)

#
# umbrella option variables
#
umbrella_defineopt (ISAL_REPO "https://github.com/intel/isa-l.git"
                    STRING "ISAL GIT repository")
umbrella_defineopt (ISAL_TAG "master" STRING "ISAL GIT tag")
umbrella_defineopt (ISAL_TAR "isal-${ISAL_TAG}.tar.gz"
                    STRING "ISAL cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (ISAL_DOWNLOAD isal ${ISAL_TAR}
                   GIT_REPOSITORY ${ISAL_REPO}
                   GIT_TAG ${ISAL_TAG})
umbrella_patchcheck (ISAL_PATCHCMD isal)

#
# create isal target.
# note: isal requires nasm (x86_64) or gas (aarch64) for assembly.
# nasm v2.15 or later suggested for full AVX-512 support.
#
ExternalProject_Add (isal DEPENDS nasm ${ISAL_DOWNLOAD} ${ISAL_PATCHCMD}
    CONFIGURE_COMMAND ${UMBRELLA_ENV} <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
    BUILD_COMMAND ${UMBRELLA_ENV} make
    INSTALL_COMMAND ${UMBRELLA_ENV} make install
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (isal prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET isal)
