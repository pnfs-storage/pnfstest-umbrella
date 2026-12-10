#
# pyyaml.cmake  umbrella for PyYAML Python YAML library
# 10-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PYYAML_REPO - url of git repository
#  PYYAML_TAG  - tag to checkout of git
#  PYYAML_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET pyyaml)

#
# check for pyyaml in system python using umbrella_prebuilt_pymod_check
#
include (umbrella/python)
umbrella_prebuilt_pymod_check(pyyaml yaml)

if (TARGET pyyaml)
    return()   # pyyaml is prebuilt or already established
endif()

#
# umbrella option variables
#
umbrella_defineopt (PYYAML_REPO "https://github.com/yaml/pyyaml.git"
                    STRING "PYYAML GIT repository")
umbrella_defineopt (PYYAML_TAG "main" STRING "PYYAML GIT tag")
umbrella_defineopt (PYYAML_TAR "pyyaml-${PYYAML_TAG}.tar.gz"
                    STRING "PYYAML cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PYYAML_DOWNLOAD pyyaml ${PYYAML_TAR}
                   GIT_REPOSITORY ${PYYAML_REPO}
                   GIT_TAG ${PYYAML_TAG})
umbrella_patchcheck (PYYAML_PATCHCMD pyyaml)

#
# depends: PyYAML uses setuptools as build backend
#
include (umbrella/setuptools)

#
# create pyyaml target.
#
ExternalProject_Add (pyyaml DEPENDS setuptools
    ${PYYAML_DOWNLOAD} ${PYYAML_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET pyyaml)
