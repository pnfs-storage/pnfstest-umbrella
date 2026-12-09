#
# liburcu.cmake  umbrella for userspace RCU library
# 08-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  LIBURCU_REPO - url of git repository
#  LIBURCU_TAG  - tag to checkout of git
#  LIBURCU_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET liburcu)

#
# umbrella option variables
#
umbrella_defineopt (LIBURCU_REPO "https://github.com/urcu/userspace-rcu"
                    STRING "LIBURCU GIT repository")
umbrella_defineopt (LIBURCU_TAG "master" STRING "LIBURCU GIT tag")
umbrella_defineopt (LIBURCU_TAR "liburcu-${LIBURCU_TAG}.tar.gz"
                    STRING "LIBURCU cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBURCU_DOWNLOAD liburcu ${LIBURCU_TAR}
                   GIT_REPOSITORY ${LIBURCU_REPO}
                   GIT_TAG ${LIBURCU_TAG})
umbrella_patchcheck (LIBURCU_PATCHCMD liburcu)

#
# create liburcu target
#
ExternalProject_Add (liburcu ${LIBURCU_DOWNLOAD} ${LIBURCU_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
                      --disable-static
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (liburcu prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/bootstrap
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET liburcu)
