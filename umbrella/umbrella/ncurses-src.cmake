#
# ncurses-src.cmake  download ncurses source without building
# 11-Dec-2026  chuck@ece.cmu.edu
#

#
# shared by ncurses.cmake and ncursesw.cmake (for wide char support)
#

if (NOT TARGET ncurses-src)

umbrella_defineopt (NCURSES_REPO "https://github.com/mirror/ncurses.git"
                    STRING "NCURSES GIT repository")
umbrella_defineopt (NCURSES_TAG "master" STRING "NCURSES GIT tag")
umbrella_defineopt (NCURSES_TAR "ncurses-${NCURSES_TAG}.tar.gz"
                    STRING "NCURSES cache tar file")

umbrella_download (NCURSES_SRC_DOWNLOAD ncurses-src ${NCURSES_TAR}
                   GIT_REPOSITORY ${NCURSES_REPO}
                   GIT_TAG ${NCURSES_TAG})
umbrella_patchcheck (NCURSES_SRC_PATCHCMD ncurses-src)

ExternalProject_Add (ncurses-src
    ${NCURSES_SRC_DOWNLOAD} ${NCURSES_SRC_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ""
    UPDATE_COMMAND "")

endif (NOT TARGET ncurses-src)
