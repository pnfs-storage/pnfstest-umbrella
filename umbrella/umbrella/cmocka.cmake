#
# cmocka.cmake  umbrella for cmocka unit testing framework
# 02-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  CMOCKA_REPO - url of git repository
#  CMOCKA_TAG  - tag to checkout of git
#  CMOCKA_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET cmocka)

#
# umbrella option variables
#
umbrella_defineopt (CMOCKA_REPO "https://git.cryptomilk.org/projects/cmocka.git"
                    STRING "CMOCKA GIT repository")
umbrella_defineopt (CMOCKA_TAG "master" STRING "CMOCKA GIT tag")
umbrella_defineopt (CMOCKA_TAR "cmocka-${CMOCKA_TAG}.tar.gz"
                    STRING "CMOCKA cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (CMOCKA_DOWNLOAD cmocka ${CMOCKA_TAR}
                   GIT_REPOSITORY ${CMOCKA_REPO}
                   GIT_TAG ${CMOCKA_TAG})
umbrella_patchcheck (CMOCKA_PATCHCMD cmocka)

#
# create cmocka target.  cmake-based build, no external deps.
#
ExternalProject_Add (cmocka ${CMOCKA_DOWNLOAD} ${CMOCKA_PATCHCMD}
    CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=${CMAKE_INSTALL_PREFIX}
               -DWITH_STATIC_LIB=OFF
               -DUNIT_TESTING=OFF
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET cmocka)
