#
# krb5.cmake  umbrella for MIT Kerberos 5
# 08-Dec-2026  chuck@ece.cmu.edu
#
# Note: the krb5 source configure script lives under src/ in the
# source tree (not at the top level).
#

#
# config:
#  KRB5_REPO - url of git repository
#  KRB5_TAG  - tag to checkout of git
#  KRB5_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET krb5)

#
# umbrella option variables
#
umbrella_defineopt (KRB5_REPO "https://github.com/krb5/krb5"
                    STRING "KRB5 GIT repository")
umbrella_defineopt (KRB5_TAG "master" STRING "KRB5 GIT tag")
umbrella_defineopt (KRB5_TAR "krb5-${KRB5_TAG}.tar.gz"
                    STRING "KRB5 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (KRB5_DOWNLOAD krb5 ${KRB5_TAR}
                   GIT_REPOSITORY ${KRB5_REPO}
                   GIT_TAG ${KRB5_TAG})
umbrella_patchcheck (KRB5_PATCHCMD krb5)

#
# create krb5 target
#
ExternalProject_Add (krb5 ${KRB5_DOWNLOAD} ${KRB5_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/src/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
                      --disable-static
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (krb5 prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen autoreconf -if
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>/src)

endif (NOT TARGET krb5)
