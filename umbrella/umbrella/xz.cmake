#
# xz.cmake  umbrella for xz compressor
# 23-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  XZ_REPO - url of git repository
#  XZ_TAG  - tag to checkout of git
#  XZ_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(xz TRY)
umbrella_prebuilt_check(xz FILE lzma.h)

if (NOT TARGET xz)

#
# umbrella option variables
#
umbrella_defineopt (XZ_REPO "https://github.com/tukaani-project/xz"
                    STRING "XZ GIT repository")
umbrella_defineopt (XZ_TAG "master" STRING "XZ GIT tag")
umbrella_defineopt (XZ_TAR "xz-${XZ_TAG}.tar.gz"
                    STRING "XZ cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (XZ_DOWNLOAD xz ${XZ_TAR}
                   GIT_REPOSITORY ${XZ_REPO}
                   GIT_TAG ${XZ_TAG})
umbrella_patchcheck (XZ_PATCHCMD xz)

# create xz target
#
ExternalProject_Add (xz ${XZ_DOWNLOAD} ${XZ_PATCHCMD}
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET xz)
