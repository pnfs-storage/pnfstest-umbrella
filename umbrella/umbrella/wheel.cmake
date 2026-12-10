#
# wheel.cmake  umbrella for python wheel package
# 10-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  WHEEL_REPO - url of git repository
#  WHEEL_TAG  - tag to checkout of git
#  WHEEL_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET wheel)

#
# check for wheel in system python using umbrella_prebuilt_pymod_check
#
include (umbrella/python)
umbrella_prebuilt_pymod_check(wheel wheel)

if (TARGET wheel)
    return()   # wheel is prebuilt or already established
endif()

#
# umbrella option variables
#
umbrella_defineopt (WHEEL_REPO "https://github.com/pypa/wheel.git"
                    STRING "WHEEL GIT repository")
umbrella_defineopt (WHEEL_TAG "main" STRING "WHEEL GIT tag")
umbrella_defineopt (WHEEL_TAR "wheel-${WHEEL_TAG}.tar.gz"
                    STRING "WHEEL cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (WHEEL_DOWNLOAD wheel ${WHEEL_TAR}
                   GIT_REPOSITORY ${WHEEL_REPO}
                   GIT_TAG ${WHEEL_TAG})
umbrella_patchcheck (WHEEL_PATCHCMD wheel)

#
# depends
#
include (umbrella/pip)
include (umbrella/flit-core)
include (umbrella/packaging)

#
# create wheel target
#
ExternalProject_Add (wheel DEPENDS pip flit-core packaging
    ${WHEEL_DOWNLOAD} ${WHEEL_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET wheel)
