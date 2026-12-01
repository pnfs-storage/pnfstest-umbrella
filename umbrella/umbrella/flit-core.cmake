#
# flit-core.cmake  umbrella for flit_core Python build backend
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  FLIT_CORE_REPO - url of git repository
#  FLIT_CORE_TAG  - tag to checkout of git
#  FLIT_CORE_TAR  - cache tar file name (default should be ok)
#


if (NOT TARGET flit-core)

include (umbrella/python)

#
# umbrella option variables
#
umbrella_defineopt (FLIT_CORE_REPO "https://github.com/pypa/flit.git"
                    STRING "FLIT_CORE GIT repository")
umbrella_defineopt (FLIT_CORE_TAG "main" STRING "FLIT_CORE GIT tag")
umbrella_defineopt (FLIT_CORE_TAR "flit-core-${FLIT_CORE_TAG}.tar.gz"
                    STRING "FLIT_CORE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (FLIT_CORE_DOWNLOAD flit-core ${FLIT_CORE_TAR}
                   GIT_REPOSITORY ${FLIT_CORE_REPO}
                   GIT_TAG ${FLIT_CORE_TAG})
umbrella_patchcheck (FLIT_CORE_PATCHCMD flit-core)

#
# create flit-core target.  flit_core is pure python that can bootstrap
# itself without any additional packages.
#
ExternalProject_Add (flit-core DEPENDS python
    ${FLIT_CORE_DOWNLOAD} ${FLIT_CORE_PATCHCMD}
    SOURCE_SUBDIR flit_core
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user <SOURCE_DIR>/flit_core
    UPDATE_COMMAND "")

endif (NOT TARGET flit-core)
