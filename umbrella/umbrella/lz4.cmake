#
# lz4.cmake  umbrella for lz4 compression library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  LZ4_REPO - url of git repository
#  LZ4_TAG  - tag to checkout of git
#  LZ4_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (lz4 TRY)
umbrella_prebuilt_check (lz4 FILE lz4.h)

if (NOT TARGET lz4)

#
# umbrella option variables
#
umbrella_defineopt (LZ4_REPO "https://github.com/lz4/lz4.git"
                    STRING "LZ4 GIT repository")
umbrella_defineopt (LZ4_TAG "dev" STRING "LZ4 GIT tag")
umbrella_defineopt (LZ4_TAR "lz4-${LZ4_TAG}.tar.gz"
                    STRING "LZ4 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LZ4_DOWNLOAD lz4 ${LZ4_TAR}
                   GIT_REPOSITORY ${LZ4_REPO}
                   GIT_TAG ${LZ4_TAG})
umbrella_patchcheck (LZ4_PATCHCMD lz4)

#
# create lz4 target.
# cmake build lives under build/cmake/ subdirectory.
#
ExternalProject_Add (lz4 ${LZ4_DOWNLOAD} ${LZ4_PATCHCMD}
    SOURCE_SUBDIR build/cmake
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET lz4)
