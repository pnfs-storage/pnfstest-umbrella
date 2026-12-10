#
# jinja2.cmake  umbrella for Jinja2 Python templating library
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  JINJA2_REPO - url of git repository
#  JINJA2_TAG  - tag to checkout of git
#  JINJA2_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET jinja2)

include (umbrella/python)
include (umbrella/pip)
include (umbrella/flit-core)
include (umbrella/markupsafe)

#
# umbrella option variables
#
umbrella_defineopt (JINJA2_REPO "https://github.com/pallets/jinja.git"
                    STRING "JINJA2 GIT repository")
umbrella_defineopt (JINJA2_TAG "main" STRING "JINJA2 GIT tag")
umbrella_defineopt (JINJA2_TAR "jinja2-${JINJA2_TAG}.tar.gz"
                    STRING "JINJA2 cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (JINJA2_DOWNLOAD jinja2 ${JINJA2_TAR}
                   GIT_REPOSITORY ${JINJA2_REPO}
                   GIT_TAG ${JINJA2_TAG})
umbrella_patchcheck (JINJA2_PATCHCMD jinja2)

#
# create jinja2 target.
#
ExternalProject_Add (jinja2 DEPENDS pip flit-core markupsafe
    ${JINJA2_DOWNLOAD} ${JINJA2_PATCHCMD}
    CONFIGURE_COMMAND sed -i
        -e "s/^license = .BSD-3-Clause./license = {text = \"BSD-3-Clause\"}/"
        -e "/^license-files = [[]/,/]/d"
        <SOURCE_DIR>/pyproject.toml
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET jinja2)
