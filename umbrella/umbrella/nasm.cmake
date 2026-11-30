#
# nasm.cmake  umbrella for Netwide Assembler
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  NASM_REPO - url of git repository
#  NASM_TAG  - tag to checkout of git
#  NASM_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (nasm TRY)
umbrella_prebuilt_check (nasm PROGRAM nasm)

if (NOT TARGET nasm)

#
# umbrella option variables
#
umbrella_defineopt (NASM_REPO "https://github.com/netwide-assembler/nasm.git"
                    STRING "NASM GIT repository")
umbrella_defineopt (NASM_TAG "master" STRING "NASM GIT tag")
umbrella_defineopt (NASM_TAR "nasm-${NASM_TAG}.tar.gz"
                    STRING "NASM cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (NASM_DOWNLOAD nasm ${NASM_TAR}
                   GIT_REPOSITORY ${NASM_REPO}
                   GIT_TAG ${NASM_TAG})
umbrella_patchcheck (NASM_PATCHCMD nasm)

#
# create nasm target.
# nasm is a standalone assembler with no library dependencies.
# INSTALL_COMMAND: touch nasm.1/ndisasm.1 before install to avoid
# failure when asciidoc/xmlto are absent (man pages not built).
#
ExternalProject_Add (nasm ${NASM_DOWNLOAD} ${NASM_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
    INSTALL_COMMAND touch <SOURCE_DIR>/nasm.1 <SOURCE_DIR>/ndisasm.1
    COMMAND make install
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (nasm prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET nasm)
