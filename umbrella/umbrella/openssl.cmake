#
# openssl.cmake  umbrella for openssl TLS/crypto library
# 27-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  OPENSSL_REPO - url of git repository
#  OPENSSL_TAG  - tag to checkout of git
#  OPENSSL_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(openssl TRY)
umbrella_prebuilt_check(openssl FILE openssl/ssl.h)

if (NOT TARGET openssl)

#
# depends
#
include (umbrella/zlib)

#
# umbrella option variables
#
umbrella_defineopt (OPENSSL_REPO "https://github.com/openssl/openssl.git"
                    STRING "OPENSSL GIT repository")
umbrella_defineopt (OPENSSL_TAG "master" STRING "OPENSSL GIT tag")
umbrella_defineopt (OPENSSL_TAR "openssl-${OPENSSL_TAG}.tar.gz"
                    STRING "OPENSSL cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (OPENSSL_DOWNLOAD openssl ${OPENSSL_TAR}
                   GIT_REPOSITORY ${OPENSSL_REPO}
                   GIT_TAG ${OPENSSL_TAG})
umbrella_patchcheck (OPENSSL_PATCHCMD openssl)

#
# create openssl target.  we use UMBRELLA_CPPFLAGS_VAL and
# UMBRELLA_LDFLAGS_VAL to help configure openssl's perl-based Configure script
#

ExternalProject_Add (openssl DEPENDS zlib
    ${OPENSSL_DOWNLOAD} ${OPENSSL_PATCHCMD}
    CONFIGURE_COMMAND env CC=${CMAKE_C_COMPILER}
                          "CPPFLAGS=${UMBRELLA_CPPFLAGS_VAL}"
                          "LDFLAGS=${UMBRELLA_LDFLAGS_VAL}"
        <SOURCE_DIR>/config
            --prefix=${CMAKE_INSTALL_PREFIX}
            --libdir=lib
            zlib
            shared
    UPDATE_COMMAND "")

endif (NOT TARGET openssl)
