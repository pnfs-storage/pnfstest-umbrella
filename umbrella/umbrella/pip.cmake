#
# pip.cmake  umbrella for pip (python package installer)
# 09-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PIP_REPO - url of git repository
#  PIP_TAG  - tag to checkout of git
#  PIP_TAR  - cache tar file name (default should be ok)
#

#
# pip.cmake only needs to install pip when we are using a prebuilt
# python install that does include pip.   (if python.cmake builds
# python from source, then it will install pip via ensurepip.)
#

if (NOT TARGET pip)

include (umbrella/python)

if (UMBRELLA_PREBUILT_CHECK_python)

    # python is prebuilt -- check if pip is also available
    umbrella_prebuilt_pymod_check(pip pip)

else()

    # python.cmake built python and ran ensurepip, so we've got it
    add_custom_target(pip ALL COMMAND "" COMMENT "Prebuilt pip target"
                      DEPENDS python)
    message(STATUS "  Using prebuilt pip target (via ensurepip)")

endif()

if (TARGET pip)
    return()   # pip is prebuilt or already established
endif()

#
# we need to bootstrap/install pip from source.  this requires
# both pip and flit-core sources.
#

include (umbrella/flit-core-src)

umbrella_defineopt (PIP_REPO "https://github.com/pypa/pip.git"
                    STRING "PIP GIT repository")
umbrella_defineopt (PIP_TAG "main" STRING "PIP GIT tag")
umbrella_defineopt (PIP_TAR "pip-${PIP_TAG}.tar.gz"
                    STRING "PIP cache tar file")

umbrella_download (PIP_DOWNLOAD pip ${PIP_TAR}
                   GIT_REPOSITORY ${PIP_REPO}
                   GIT_TAG ${PIP_TAG})
umbrella_patchcheck (PIP_PATCHCMD pip)

#
# bootstrap/install pip by adding both their sources to PYTHONPATH
# together (since they depend on each other).  this prevents a
# circular dependency.
#
ExternalProject_Add (pip DEPENDS python flit-core-src
    ${PIP_DOWNLOAD} ${PIP_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV}
        PYTHONPATH=<SOURCE_DIR>/src:<SOURCE_DIR>/../../../flit-core-src-prefix/src/flit-core-src/flit_core
        python3 -m pip install
            --no-build-isolation
            --no-index
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-user
            <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET pip)
