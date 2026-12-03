#
# capstone.cmake  umbrella for capstone disassembly framework
# 02-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  CAPSTONE_REPO - url of git repository
#  CAPSTONE_TAG  - tag to checkout of git
#  CAPSTONE_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET capstone)

#
# umbrella option variables
#
umbrella_defineopt (CAPSTONE_REPO "https://github.com/capstone-engine/capstone.git"
                    STRING "CAPSTONE GIT repository")
umbrella_defineopt (CAPSTONE_TAG "master" STRING "CAPSTONE GIT tag")
umbrella_defineopt (CAPSTONE_TAR "capstone-${CAPSTONE_TAG}.tar.gz"
                    STRING "CAPSTONE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (CAPSTONE_DOWNLOAD capstone ${CAPSTONE_TAR}
                   GIT_REPOSITORY ${CAPSTONE_REPO}
                   GIT_TAG ${CAPSTONE_TAG})
umbrella_patchcheck (CAPSTONE_PATCHCMD capstone)

#
# create capstone target.  cmake-based build.
#
ExternalProject_Add (capstone ${CAPSTONE_DOWNLOAD} ${CAPSTONE_PATCHCMD}
    CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=${CMAKE_INSTALL_PREFIX}
               -DCAPSTONE_BUILD_SHARED=ON
               -DCAPSTONE_BUILD_STATIC=OFF
               -DCAPSTONE_BUILD_TESTS=OFF
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET capstone)
