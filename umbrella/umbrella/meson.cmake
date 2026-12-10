#
# meson.cmake  umbrella for meson build system
# 29-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  MESON_REPO - url of git repository
#  MESON_TAG  - tag to checkout of git
#  MESON_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(meson TRY)
umbrella_prebuilt_check(meson PROGRAM meson)

if (NOT TARGET meson)

#
# depends
#
include (umbrella/python)
include (umbrella/pip)

#
# umbrella option variables
#
umbrella_defineopt (MESON_REPO "https://github.com/mesonbuild/meson.git"
                    STRING "MESON GIT repository")
umbrella_defineopt (MESON_TAG "master" STRING "MESON GIT tag")
umbrella_defineopt (MESON_TAR "meson-${MESON_TAG}.tar.gz"
                    STRING "MESON cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (MESON_DOWNLOAD meson ${MESON_TAR}
                   GIT_REPOSITORY ${MESON_REPO}
                   GIT_TAG ${MESON_TAG})
umbrella_patchcheck (MESON_PATCHCMD meson)

#
# create meson target.  meson is pure python so we install it via pip.
# --no-build-isolation avoids pip trying to fetch build deps from the
# network (important for air-gapped builds).
#
ExternalProject_Add (meson DEPENDS pip
    ${MESON_DOWNLOAD} ${MESON_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-build-isolation
            --no-user --ignore-installed
            <SOURCE_DIR>
    UPDATE_COMMAND "")

endif (NOT TARGET meson)
