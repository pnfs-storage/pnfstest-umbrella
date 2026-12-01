#
# zlib.cmake  umbrella for zlib compression library
# 27-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  ZLIB_REPO - url of git repository
#  ZLIB_TAG  - tag to checkout of git
#  ZLIB_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(zlib TRY)
umbrella_prebuilt_check(zlib FILE zlib.h)

if (NOT TARGET zlib)

#
# umbrella option variables
#
umbrella_defineopt (ZLIB_REPO "https://github.com/madler/zlib.git"
                    STRING "ZLIB GIT repository")
umbrella_defineopt (ZLIB_TAG "master" STRING "ZLIB GIT tag")
umbrella_defineopt (ZLIB_TAR "zlib-${ZLIB_TAG}.tar.gz"
                    STRING "ZLIB cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (ZLIB_DOWNLOAD zlib ${ZLIB_TAR}
                   GIT_REPOSITORY ${ZLIB_REPO}
                   GIT_TAG ${ZLIB_TAG})
umbrella_patchcheck (ZLIB_PATCHCMD zlib)

#
# create zlib target
#
ExternalProject_Add (zlib ${ZLIB_DOWNLOAD} ${ZLIB_PATCHCMD}
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET zlib)
