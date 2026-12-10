#
# vcs-versioning.cmake  umbrella for the vcs-versioning library
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  VCS_VERSIONING_REPO - url of git repository
#  VCS_VERSIONING_TAG  - tag to checkout of git
#  VCS_VERSIONING_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET vcs-versioning)

include (umbrella/python)
include (umbrella/pip)
include (umbrella/packaging)

#
# umbrella option variables
#
umbrella_defineopt (VCS_VERSIONING_REPO
                    "https://github.com/pypa/setuptools-scm.git"
                    STRING "VCS_VERSIONING GIT repository")
umbrella_defineopt (VCS_VERSIONING_TAG "main" STRING "VCS_VERSIONING GIT tag")
umbrella_defineopt (VCS_VERSIONING_TAR
                    "vcs-versioning-${VCS_VERSIONING_TAG}.tar.gz"
                    STRING "VCS_VERSIONING cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (VCS_VERSIONING_DOWNLOAD vcs-versioning ${VCS_VERSIONING_TAR}
                   GIT_REPOSITORY ${VCS_VERSIONING_REPO}
                   GIT_TAG ${VCS_VERSIONING_TAG})
umbrella_patchcheck (VCS_VERSIONING_PATCHCMD vcs-versioning)

#
# create vcs-versioning target.
#
ExternalProject_Add (vcs-versioning DEPENDS pip packaging
    ${VCS_VERSIONING_DOWNLOAD} ${VCS_VERSIONING_PATCHCMD}
    SOURCE_SUBDIR vcs-versioning
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-deps --no-user --ignore-installed
            <SOURCE_DIR>/vcs-versioning
    UPDATE_COMMAND "")

endif (NOT TARGET vcs-versioning)
