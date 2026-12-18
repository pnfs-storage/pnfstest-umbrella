#
# setuptools.cmake  umbrella for python setuptools
# 09-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  SETUPTOOLS_REPO - url of git repository
#  SETUPTOOLS_TAG  - tag to checkout of git
#  SETUPTOOLS_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET setuptools)

#
# depends
#
include (umbrella/flit-core)
include (umbrella/packaging)
include (umbrella/pip)
include (umbrella/python)
include (umbrella/wheel)

#
# check for system python setuptools, if found add with the given depends
#
umbrella_prebuilt_pymod_check(setuptools setuptools flit-core packaging
                              pip python wheel)

if (TARGET setuptools)
    return()   # setuptools is prebuilt or already established
endif()

#
# umbrella option variables
#
umbrella_defineopt (SETUPTOOLS_REPO "https://github.com/pypa/setuptools.git"
                    STRING "SETUPTOOLS GIT repository")
umbrella_defineopt (SETUPTOOLS_TAG "main" STRING "SETUPTOOLS GIT tag")
umbrella_defineopt (SETUPTOOLS_TAR "setuptools-${SETUPTOOLS_TAG}.tar.gz"
                    STRING "SETUPTOOLS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (SETUPTOOLS_DOWNLOAD setuptools ${SETUPTOOLS_TAR}
                   GIT_REPOSITORY ${SETUPTOOLS_REPO}
                   GIT_TAG ${SETUPTOOLS_TAG})
umbrella_patchcheck (SETUPTOOLS_PATCHCMD setuptools)

#
# create setuptools target
#
ExternalProject_Add (setuptools DEPENDS flit-core packaging pip wheel
    ${SETUPTOOLS_DOWNLOAD} ${SETUPTOOLS_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV}
        PYTHONPATH=<SOURCE_DIR>
        python3 <SOURCE_DIR>/setup.py install
            --prefix=${CMAKE_INSTALL_PREFIX}
    UPDATE_COMMAND "")

endif (NOT TARGET setuptools)
