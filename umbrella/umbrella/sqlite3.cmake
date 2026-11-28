#
# sqlite3.cmake  umbrella for sqlite3 database
# 23-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  SQLITE3_REPO - url of git repository
#  SQLITE3_TAG  - tag to checkout of git
#  SQLITE3_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(sqlite3 TRY)
umbrella_prebuilt_check(sqlite3 FILE sqlite3.h)

if (NOT TARGET sqlite3)

#
# umbrella option variables
#
umbrella_defineopt (SQLITE3_REPO "https://github.com/sqlite/sqlite.git"
                    STRING "SQLITE3 GIT repository")
umbrella_defineopt (SQLITE3_TAG "master" STRING "SQLITE3 GIT tag")
umbrella_defineopt (SQLITE3_TAR "sqlite3-${SQLITE3_TAG}.tar.gz"
                    STRING "SQLITE3 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (SQLITE3_DOWNLOAD sqlite3 ${SQLITE3_TAR}
                   GIT_REPOSITORY ${SQLITE3_REPO}
                   GIT_TAG ${SQLITE3_TAG})
umbrella_patchcheck (SQLITE3_PATCHCMD sqlite3)

#
# depends
#
include (umbrella/readline)

#
# sqlite uses a non-autoconfig based configure script that appears
# to remove CPPFLAGS from compiles that use readline (why?).   instead
# it has a flag "--with-readline-cflags" ... so let's put CPPFLAGS
# in that too using UMBRELLA_CPPFLAGS_VAL.   LDFLAGS appears to be ok.
#

#
# create sqlite3 target
#
ExternalProject_Add (sqlite3 DEPENDS readline
    ${SQLITE3_DOWNLOAD} ${SQLITE3_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-readline
                      --with-readline-cflags="${UMBRELLA_CPPFLAGS_VAL}"
                      --enable-shared
    UPDATE_COMMAND "")

endif (NOT TARGET sqlite3)
