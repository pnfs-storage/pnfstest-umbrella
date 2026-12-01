#
# patchelf.cmake  umbrella for patchelf ELF binary patching utility
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PATCHELF_REPO - url of git repository
#  PATCHELF_TAG  - tag to checkout of git
#  PATCHELF_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_check (patchelf PROGRAM patchelf)

if (NOT TARGET patchelf)

#
# umbrella option variables
#
umbrella_defineopt (PATCHELF_REPO "https://github.com/NixOS/patchelf.git"
                    STRING "PATCHELF GIT repository")
umbrella_defineopt (PATCHELF_TAG "master" STRING "PATCHELF GIT tag")
umbrella_defineopt (PATCHELF_TAR "patchelf-${PATCHELF_TAG}.tar.gz"
                    STRING "PATCHELF cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PATCHELF_DOWNLOAD patchelf ${PATCHELF_TAR}
                   GIT_REPOSITORY ${PATCHELF_REPO}
                   GIT_TAG ${PATCHELF_TAG})
umbrella_patchcheck (PATCHELF_PATCHCMD patchelf)

#
# create patchelf target.
# autotools build.
#
ExternalProject_Add (patchelf ${PATCHELF_DOWNLOAD} ${PATCHELF_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
    UPDATE_COMMAND "")

ExternalProject_Add_Step (patchelf prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/bootstrap.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET patchelf)
