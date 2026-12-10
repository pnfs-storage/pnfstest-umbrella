#
# scons.cmake  umbrella for SCONS python build scripts
# 29-Aug-2019  chuck@ece.cmu.edu
#

#
# config:
#  SCONS_REPO - url of git repository
#  SCONS_TAG  - tag to checkout of git
#  SCONS_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET scons)

#
# umbrella option variables
#
umbrella_defineopt (SCONS_REPO "https://github.com/SCons/scons.git"
                    STRING "SCONS GIT repository")
umbrella_defineopt (SCONS_TAG "master" STRING "SCONS GIT tag")
umbrella_defineopt (SCONS_TAR "scons-${SCONS_TAG}.tar.gz" STRING
                    "SCONS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (SCONS_DOWNLOAD scons ${SCONS_TAR}
                   GIT_REPOSITORY ${SCONS_REPO}
                   GIT_TAG ${SCONS_TAG})
umbrella_patchcheck (SCONS_PATCHCMD scons)

#
# depends
#
include (umbrella/python)
include (umbrella/pip)

#
# create scons target
#
# uses standard pyproject.toml/setuptools build system.  we do that
# via INSTALL_COMMAND with --no-build-isolation to avoid pip trying
# to fetch build depends (cache-based umbrella builds may not have
# network access).
#
# XXX: use sed to remove PEP 639 'license = "MIT"' statements since
# current OS distributions have older setup setuptools that don't
# understand the new format (the scons devs jumped the gun, SMH).
# the license info is optional metadata that is not needed to run scons.
# let's just get rid of it.
#
ExternalProject_Add (scons DEPENDS pip
    ${SCONS_DOWNLOAD} ${SCONS_PATCHCMD}
    CONFIGURE_COMMAND sed -i
        -e "s/^license = .MIT./license = {text = \"MIT\"}/"
        -e "/^license-files = [[]/,/]/d"
        <SOURCE_DIR>/pyproject.toml
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation
            --no-user --ignore-installed
            <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET scons)
