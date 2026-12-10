#
# distro.cmake  umbrella for distro Python OS platform information library
# 10-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  DISTRO_REPO - url of git repository
#  DISTRO_TAG  - tag to checkout of git
#  DISTRO_TAR  - cache tar file name (default should be ok)
#

if (NOT TARGET distro)

#
# check for distro in system python using umbrella_prebuilt_pymod_check
#
include (umbrella/python)
umbrella_prebuilt_pymod_check(distro distro)

if (TARGET distro)
    return()   # distro is prebuilt or already established
endif()

#
# umbrella option variables
#
umbrella_defineopt (DISTRO_REPO "https://github.com/python-distro/distro.git"
                    STRING "DISTRO GIT repository")
umbrella_defineopt (DISTRO_TAG "master" STRING "DISTRO GIT tag")
umbrella_defineopt (DISTRO_TAR "distro-${DISTRO_TAG}.tar.gz"
                    STRING "DISTRO cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (DISTRO_DOWNLOAD distro ${DISTRO_TAR}
                   GIT_REPOSITORY ${DISTRO_REPO}
                   GIT_TAG ${DISTRO_TAG})
umbrella_patchcheck (DISTRO_PATCHCMD distro)

#
# depends: distro uses setuptools as build backend
#
include (umbrella/setuptools)

#
# create distro target.
#
ExternalProject_Add (distro DEPENDS setuptools
    ${DISTRO_DOWNLOAD} ${DISTRO_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation --no-user --ignore-installed <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET distro)
