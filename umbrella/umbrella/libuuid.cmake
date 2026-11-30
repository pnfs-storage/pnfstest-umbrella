#
# libuuid.cmake  umbrella for libuuid package
# 01-Oct-2017  chuck@ece.cmu.edu
#

#
# config:
#  LIBUUID_REPO - url of git repository
#  LIBUUID_TAG  - tag to checkout of git
#  LIBUUID_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default (libuuid TRY)
umbrella_prebuilt_check (libuuid FILE uuid/uuid.h)

if (NOT TARGET libuuid)

#
# umbrella option variables
#
umbrella_defineopt (LIBUUID_REPO "https://github.com/util-linux/util-linux.git"
                    STRING "LIBUUID GIT repository")
umbrella_defineopt (LIBUUID_TAG "master" STRING "LIBUUID GIT tag")
umbrella_defineopt (LIBUUID_TAR "libuuid-${LIBUUID_TAG}.tar.gz"
                    STRING "LIBUUID cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (LIBUUID_DOWNLOAD libuuid ${LIBUUID_TAR}
                   GIT_REPOSITORY ${LIBUUID_REPO}
                   GIT_TAG ${LIBUUID_TAG})
umbrella_patchcheck (LIBUUID_PATCHCMD libuuid)

#
# create libuuid target.
# util-linux is a large package; we only want libuuid from it.
# --disable-all-programs: skip all the utilities (fdisk, mount, etc.)
# --enable-libuuid: explicitly enable the uuid library
#
ExternalProject_Add (libuuid ${LIBUUID_DOWNLOAD} ${LIBUUID_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --without-ncurses
                      --disable-all-programs
                      --enable-libuuid
                      --disable-bash-completion
                      --disable-colors-default
                      --disable-nls
    UPDATE_COMMAND "")

#
# add extra autogen prepare step
#
ExternalProject_Add_Step (libuuid prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET libuuid)
