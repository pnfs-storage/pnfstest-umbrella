#
# bzip2.cmake  umbrella for bzip2 compressor
# 23-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  BZIP2_REPO - url of git repository
#  BZIP2_TAG  - tag to checkout of git
#  BZIP2_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(bzip2 TRY)
umbrella_prebuilt_check(bzip2 FILE bzlib.h)

if (NOT TARGET bzip2)

#
# umbrella option variables
#
# use libarchive/bzip2 from github; gitlab version can give rate limit errs
#
#     https://gitlab.com/federicomenaquintero/bzip2
#
umbrella_defineopt (BZIP2_REPO "https://github.com/libarchive/bzip2"
                    STRING "BZIP2 GIT repository")
umbrella_defineopt (BZIP2_TAG "master" STRING "BZIP2 GIT tag")
umbrella_defineopt (BZIP2_TAR "bzip2-${BZIP2_TAG}.tar.gz"
                    STRING "BZIP2 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (BZIP2_DOWNLOAD bzip2 ${BZIP2_TAR}
                   GIT_REPOSITORY ${BZIP2_REPO}
                   GIT_TAG ${BZIP2_TAG})
umbrella_patchcheck (BZIP2_PATCHCMD bzip2)

# create bzip2 target
#
ExternalProject_Add (bzip2 ${BZIP2_DOWNLOAD} ${BZIP2_PATCHCMD}
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET bzip2)
