#
# flit-scm.cmake  umbrella for flit_scm Python build backend
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  FLIT_SCM_REPO - url of git repository
#  FLIT_SCM_TAG  - tag to checkout of git
#  FLIT_SCM_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET flit-scm)

include (umbrella/python)
include (umbrella/pip)
include (umbrella/flit-core)
include (umbrella/setuptools-scm)

#
# umbrella option variables
#
umbrella_defineopt (FLIT_SCM_REPO
                    "https://gitlab.com/WillDaSilva/flit_scm.git"
                    STRING "FLIT_SCM GIT repository")
umbrella_defineopt (FLIT_SCM_TAG "main" STRING "FLIT_SCM GIT tag")
umbrella_defineopt (FLIT_SCM_TAR "flit-scm-${FLIT_SCM_TAG}.tar.gz"
                    STRING "FLIT_SCM cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (FLIT_SCM_DOWNLOAD flit-scm ${FLIT_SCM_TAR}
                   GIT_REPOSITORY ${FLIT_SCM_REPO}
                   GIT_TAG ${FLIT_SCM_TAG})
umbrella_patchcheck (FLIT_SCM_PATCHCMD flit-scm)

#
# create flit-scm target.
#
ExternalProject_Add (flit-scm DEPENDS pip flit-core setuptools-scm
    ${FLIT_SCM_DOWNLOAD} ${FLIT_SCM_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET flit-scm)
