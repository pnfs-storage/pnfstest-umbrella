#
# markupsafe.cmake  umbrella for MarkupSafe Python string safety library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  MARKUPSAFE_REPO - url of git repository
#  MARKUPSAFE_TAG  - tag to checkout of git
#  MARKUPSAFE_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET markupsafe)

include (umbrella/python)
include (umbrella/pip)

#
# umbrella option variables
#
umbrella_defineopt (MARKUPSAFE_REPO "https://github.com/pallets/markupsafe.git"
                    STRING "MARKUPSAFE GIT repository")
umbrella_defineopt (MARKUPSAFE_TAG "main" STRING "MARKUPSAFE GIT tag")
umbrella_defineopt (MARKUPSAFE_TAR "markupsafe-${MARKUPSAFE_TAG}.tar.gz"
                    STRING "MARKUPSAFE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (MARKUPSAFE_DOWNLOAD markupsafe ${MARKUPSAFE_TAR}
                   GIT_REPOSITORY ${MARKUPSAFE_REPO}
                   GIT_TAG ${MARKUPSAFE_TAG})
umbrella_patchcheck (MARKUPSAFE_PATCHCMD markupsafe)

#
# create markupsafe target.
# C extension: pip builds and installs from source.
#
ExternalProject_Add (markupsafe DEPENDS pip
    ${MARKUPSAFE_DOWNLOAD} ${MARKUPSAFE_PATCHCMD}
    CONFIGURE_COMMAND sed -i
        -e "s/^license = .BSD-3-Clause./license = {text = \"BSD-3-Clause\"}/"
        -e "/^license-files = [[]/,/]/d"
        <SOURCE_DIR>/pyproject.toml
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET markupsafe)
