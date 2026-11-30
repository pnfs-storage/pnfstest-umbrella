#
# isal_crypto.cmake  umbrella for Intel ISA-L Crypto library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  ISAL_CRYPTO_REPO - url of git repository
#  ISAL_CRYPTO_TAG  - tag to checkout of git
#  ISAL_CRYPTO_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (isal_crypto TRY)
umbrella_prebuilt_check (isal_crypto FILE isa-l_crypto.h)

if (NOT TARGET isal_crypto)

#
# depends
#
include (umbrella/nasm)

#
# umbrella option variables
#
umbrella_defineopt (ISAL_CRYPTO_REPO "https://github.com/intel/isa-l_crypto.git"
                    STRING "ISAL_CRYPTO GIT repository")
umbrella_defineopt (ISAL_CRYPTO_TAG "master" STRING "ISAL_CRYPTO GIT tag")
umbrella_defineopt (ISAL_CRYPTO_TAR "isal_crypto-${ISAL_CRYPTO_TAG}.tar.gz"
                    STRING "ISAL_CRYPTO cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (ISAL_CRYPTO_DOWNLOAD isal_crypto ${ISAL_CRYPTO_TAR}
                   GIT_REPOSITORY ${ISAL_CRYPTO_REPO}
                   GIT_TAG ${ISAL_CRYPTO_TAG})
umbrella_patchcheck (ISAL_CRYPTO_PATCHCMD isal_crypto)

#
# create isal_crypto target.
# note: requires nasm (x86_64) or gas (aarch64) for assembly.
#
ExternalProject_Add (isal_crypto DEPENDS nasm ${ISAL_CRYPTO_DOWNLOAD} ${ISAL_CRYPTO_PATCHCMD}
    BUILD_IN_SOURCE 1
    CONFIGURE_COMMAND ${UMBRELLA_ENV} <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
    BUILD_COMMAND ${UMBRELLA_ENV} make
    INSTALL_COMMAND ${UMBRELLA_ENV} make install
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (isal_crypto prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET isal_crypto)
