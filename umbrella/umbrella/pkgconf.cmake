#
# pkgconf.cmake  umbrella for pkgconf (pkg-config replacement)
# 16-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PKGCONF_REPO - url of git repository
#  PKGCONF_TAG  - tag to checkout of git
#  PKGCONF_TAR  - cache tar file name (default should be ok)
#
# we install a pkg-config symlink for existing build systems to find.
#

umbrella_prebuilt_default (pkgconf TRY)
umbrella_prebuilt_check (pkgconf PROGRAM pkg-config)

if (NOT TARGET pkgconf)

#
# depends
#
include (umbrella/meson)
include (umbrella/ninja)

#
# umbrella option variables
#
umbrella_defineopt (PKGCONF_REPO "https://github.com/pkgconf/pkgconf.git"
                    STRING "PKGCONF GIT repository")
umbrella_defineopt (PKGCONF_TAG "main" STRING "PKGCONF GIT tag")
umbrella_defineopt (PKGCONF_TAR "pkgconf-${PKGCONF_TAG}.tar.gz"
                    STRING "PKGCONF cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PKGCONF_DOWNLOAD pkgconf ${PKGCONF_TAR}
                   GIT_REPOSITORY ${PKGCONF_REPO}
                   GIT_TAG ${PKGCONF_TAG})
umbrella_patchcheck (PKGCONF_PATCHCMD pkgconf)

#
# create pkgconf target.
# after install, create a pkg-config symlink so build systems find it.
#
ExternalProject_Add (pkgconf DEPENDS meson ninja
    ${PKGCONF_DOWNLOAD} ${PKGCONF_PATCHCMD}
    CONFIGURE_COMMAND
        ${UMBRELLA_MESON_ENV} meson setup <BINARY_DIR> <SOURCE_DIR>
        --prefix=${CMAKE_INSTALL_PREFIX}
        --libdir=lib
        --buildtype=release
    BUILD_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${UMBRELLA_ENV} ninja -C <BINARY_DIR> install
        COMMAND ${CMAKE_COMMAND} -E create_symlink
            ${CMAKE_INSTALL_PREFIX}/bin/pkgconf
            ${CMAKE_INSTALL_PREFIX}/bin/pkg-config
    UPDATE_COMMAND "")

endif (NOT TARGET pkgconf)
