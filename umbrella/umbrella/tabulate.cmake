#
# tabulate.cmake  umbrella for tabulate Python table formatting library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  TABULATE_REPO - url of git repository
#  TABULATE_TAG  - tag to checkout of git
#  TABULATE_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET tabulate)

include (umbrella/python)
include (umbrella/pip)
include (umbrella/flit-scm)

#
# umbrella option variables
#
umbrella_defineopt (TABULATE_REPO "https://github.com/astanin/python-tabulate.git"
                    STRING "TABULATE GIT repository")
umbrella_defineopt (TABULATE_TAG "master" STRING "TABULATE GIT tag")
umbrella_defineopt (TABULATE_TAR "tabulate-${TABULATE_TAG}.tar.gz"
                    STRING "TABULATE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (TABULATE_DOWNLOAD tabulate ${TABULATE_TAR}
                   GIT_REPOSITORY ${TABULATE_REPO}
                   GIT_TAG ${TABULATE_TAG})
umbrella_patchcheck (TABULATE_PATCHCMD tabulate)

#
# create tabulate target.
#
ExternalProject_Add (tabulate DEPENDS pip flit-scm
    ${TABULATE_DOWNLOAD} ${TABULATE_PATCHCMD}
    CONFIGURE_COMMAND sed -i
        -e "s/^license = .MIT./license = {text = \"MIT\"}/"
        -e "/^license-files = /d"
        <SOURCE_DIR>/pyproject.toml
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET tabulate)
