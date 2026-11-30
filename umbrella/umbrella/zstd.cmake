#
# zstd.cmake  umbrella for Zstandard compression library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  ZSTD_REPO - url of git repository
#  ZSTD_TAG  - tag to checkout of git
#  ZSTD_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (zstd TRY)
umbrella_prebuilt_check (zstd FILE zstd.h)

if (NOT TARGET zstd)

#
# umbrella option variables
#
umbrella_defineopt (ZSTD_REPO "https://github.com/facebook/zstd.git"
                    STRING "ZSTD GIT repository")
umbrella_defineopt (ZSTD_TAG "dev" STRING "ZSTD GIT tag")
umbrella_defineopt (ZSTD_TAR "zstd-${ZSTD_TAG}.tar.gz"
                    STRING "ZSTD cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (ZSTD_DOWNLOAD zstd ${ZSTD_TAR}
                   GIT_REPOSITORY ${ZSTD_REPO}
                   GIT_TAG ${ZSTD_TAG})
umbrella_patchcheck (ZSTD_PATCHCMD zstd)

#
# create zstd target.
# SOURCE_SUBDIR: zstd's CMakeLists.txt is under build/cmake, not the root.
# ZSTD_BUILD_PROGRAMS=OFF: skip the zstd CLI tool, we only need the library.
#
ExternalProject_Add (zstd ${ZSTD_DOWNLOAD} ${ZSTD_PATCHCMD}
    SOURCE_SUBDIR build/cmake
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET zstd)
