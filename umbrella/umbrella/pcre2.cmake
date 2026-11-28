#
# pcre2.cmake  umbrella for pcre2 perl-compatible regular expressions lib
# 27-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  PCRE2_REPO - url of git repository
#  PCRE2_TAG  - tag to checkout of git
#  PCRE2_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(pcre2 TRY)
umbrella_prebuilt_check(pcre2 FILE pcre2.h)

if (NOT TARGET pcre2)

#
# depends
#
include (umbrella/bzip2)
include (umbrella/zlib)

#
# umbrella option variables
#
umbrella_defineopt (PCRE2_REPO "https://github.com/PCRE2Project/pcre2.git"
                    STRING "PCRE2 GIT repository")
umbrella_defineopt (PCRE2_TAG "main" STRING "PCRE2 GIT tag")
umbrella_defineopt (PCRE2_TAR "pcre2-${PCRE2_TAG}.tar.gz"
                    STRING "PCRE2 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PCRE2_DOWNLOAD pcre2 ${PCRE2_TAR}
                   GIT_REPOSITORY ${PCRE2_REPO}
                   GIT_TAG ${PCRE2_TAG})
umbrella_patchcheck (PCRE2_PATCHCMD pcre2)

#
# create pcre2 target
#
ExternalProject_Add (pcre2 DEPENDS bzip2 zlib
    ${PCRE2_DOWNLOAD} ${PCRE2_PATCHCMD}
    CMAKE_ARGS -DBUILD_SHARED_LIBS=ON
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET pcre2)
