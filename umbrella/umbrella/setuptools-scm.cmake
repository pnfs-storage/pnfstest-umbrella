#
# setuptools-scm.cmake  umbrella for setuptools_scm version detection tool
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  SETUPTOOLS_SCM_REPO - url of git repository
#  SETUPTOOLS_SCM_TAG  - tag to checkout of git
#  SETUPTOOLS_SCM_TAR  - cache tar file name (default should be ok)
#


if (NOT TARGET setuptools-scm)

include (umbrella/python)
include (umbrella/packaging)
include (umbrella/vcs-versioning)

#
# umbrella option variables
#
umbrella_defineopt (SETUPTOOLS_SCM_REPO
                    "https://github.com/pypa/setuptools_scm.git"
                    STRING "SETUPTOOLS_SCM GIT repository")
umbrella_defineopt (SETUPTOOLS_SCM_TAG "main" STRING "SETUPTOOLS_SCM GIT tag")
umbrella_defineopt (SETUPTOOLS_SCM_TAR
                    "setuptools-scm-${SETUPTOOLS_SCM_TAG}.tar.gz"
                    STRING "SETUPTOOLS_SCM cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (SETUPTOOLS_SCM_DOWNLOAD setuptools-scm ${SETUPTOOLS_SCM_TAR}
                   GIT_REPOSITORY ${SETUPTOOLS_SCM_REPO}
                   GIT_TAG ${SETUPTOOLS_SCM_TAG})
umbrella_patchcheck (SETUPTOOLS_SCM_PATCHCMD setuptools-scm)

#
# create setuptools-scm target.
#
ExternalProject_Add (setuptools-scm DEPENDS python packaging vcs-versioning
    ${SETUPTOOLS_SCM_DOWNLOAD} ${SETUPTOOLS_SCM_PATCHCMD}
    CONFIGURE_COMMAND sed -i
        -e "s/^license = .MIT./license = {text = \"MIT\"}/"
        -e "/^license-files = [[]/,/]/d"
        <SOURCE_DIR>/pyproject.toml
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
        --prefix=${CMAKE_INSTALL_PREFIX}
        --no-build-isolation --no-deps --no-user
        <SOURCE_DIR>/setuptools-scm
    UPDATE_COMMAND "")

endif (NOT TARGET setuptools-scm)
