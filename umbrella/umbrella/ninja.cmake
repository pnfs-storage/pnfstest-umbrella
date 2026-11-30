#
# ninja.cmake  umbrella for ninja build tool
# 29-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  NINJA_REPO - url of git repository
#  NINJA_TAG  - tag to checkout of git
#  NINJA_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(ninja TRY)
umbrella_prebuilt_check(ninja PROGRAM ninja)

if (NOT TARGET ninja)

#
# umbrella option variables
#
umbrella_defineopt (NINJA_REPO "https://github.com/ninja-build/ninja.git"
                    STRING "NINJA GIT repository")
umbrella_defineopt (NINJA_TAG "master" STRING "NINJA GIT tag")
umbrella_defineopt (NINJA_TAR "ninja-${NINJA_TAG}.tar.gz"
                    STRING "NINJA cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (NINJA_DOWNLOAD ninja ${NINJA_TAR}
                   GIT_REPOSITORY ${NINJA_REPO}
                   GIT_TAG ${NINJA_TAG})
umbrella_patchcheck (NINJA_PATCHCMD ninja)

#
# create ninja target.   warnings about missing re2c lexer can be
# ignored (relevant only if you are changing ninja internals).
#
ExternalProject_Add (ninja ${NINJA_DOWNLOAD} ${NINJA_PATCHCMD}
    CMAKE_ARGS -DBUILD_TESTING=OFF
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET ninja)
