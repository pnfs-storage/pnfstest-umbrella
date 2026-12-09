#
# jemalloc.cmake  umbrella for jemalloc memory allocator
# 08-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  JEMALLOC_REPO - url of git repository
#  JEMALLOC_TAG  - tag to checkout of git
#  JEMALLOC_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET jemalloc)

#
# umbrella option variables
#
umbrella_defineopt (JEMALLOC_REPO "https://github.com/jemalloc/jemalloc"
                    STRING "JEMALLOC GIT repository")
umbrella_defineopt (JEMALLOC_TAG "master" STRING "JEMALLOC GIT tag")
umbrella_defineopt (JEMALLOC_TAR "jemalloc-${JEMALLOC_TAG}.tar.gz"
                    STRING "JEMALLOC cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (JEMALLOC_DOWNLOAD jemalloc ${JEMALLOC_TAR}
                   GIT_REPOSITORY ${JEMALLOC_REPO}
                   GIT_TAG ${JEMALLOC_TAG})
umbrella_patchcheck (JEMALLOC_PATCHCMD jemalloc)

#
# create jemalloc target
#
ExternalProject_Add (jemalloc ${JEMALLOC_DOWNLOAD} ${JEMALLOC_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
                      --disable-static
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (jemalloc prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET jemalloc)
