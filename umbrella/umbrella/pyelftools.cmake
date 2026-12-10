#
# pyelftools.cmake  umbrella for pyelftools Python ELF/DWARF parsing library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  PYELFTOOLS_REPO - url of git repository
#  PYELFTOOLS_TAG  - tag to checkout of git
#  PYELFTOOLS_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_check (pyelftools PROGRAM readelf.py)

if (NOT TARGET pyelftools)

include (umbrella/python)
include (umbrella/pip)

#
# umbrella option variables
#
umbrella_defineopt (PYELFTOOLS_REPO "https://github.com/eliben/pyelftools.git"
                    STRING "PYELFTOOLS GIT repository")
umbrella_defineopt (PYELFTOOLS_TAG "main" STRING "PYELFTOOLS GIT tag")
umbrella_defineopt (PYELFTOOLS_TAR "pyelftools-${PYELFTOOLS_TAG}.tar.gz"
                    STRING "PYELFTOOLS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PYELFTOOLS_DOWNLOAD pyelftools ${PYELFTOOLS_TAR}
                   GIT_REPOSITORY ${PYELFTOOLS_REPO}
                   GIT_TAG ${PYELFTOOLS_TAG})
umbrella_patchcheck (PYELFTOOLS_PATCHCMD pyelftools)

#
# create pyelftools target.
#
ExternalProject_Add (pyelftools DEPENDS pip
    ${PYELFTOOLS_DOWNLOAD} ${PYELFTOOLS_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-compile --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET pyelftools)
