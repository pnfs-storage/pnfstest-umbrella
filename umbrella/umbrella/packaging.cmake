#
# packaging.cmake  umbrella for the Python packaging library
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PACKAGING_REPO - url of git repository
#  PACKAGING_TAG  - tag to checkout of git
#  PACKAGING_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET packaging)

include (umbrella/flit-core)
include (umbrella/pip)

#
# umbrella option variables
#
umbrella_defineopt (PACKAGING_REPO "https://github.com/pypa/packaging.git"
                    STRING "PACKAGING GIT repository")
umbrella_defineopt (PACKAGING_TAG "main" STRING "PACKAGING GIT tag")
umbrella_defineopt (PACKAGING_TAR "packaging-${PACKAGING_TAG}.tar.gz"
                    STRING "PACKAGING cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PACKAGING_DOWNLOAD packaging ${PACKAGING_TAR}
                   GIT_REPOSITORY ${PACKAGING_REPO}
                   GIT_TAG ${PACKAGING_TAG})
umbrella_patchcheck (PACKAGING_PATCHCMD packaging)

#
# create packaging target.
#
ExternalProject_Add (packaging DEPENDS flit-core pip
    ${PACKAGING_DOWNLOAD} ${PACKAGING_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-deps --no-user --ignore-installed
            <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET packaging)
