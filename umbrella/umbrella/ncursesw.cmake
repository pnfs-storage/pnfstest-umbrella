#
# ncursesw.cmake  umbrella for ncurses terminal library (wide character build)
# 11-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  NCURSES_REPO - url of git repository  (via ncurses-src.cmake)
#  NCURSES_TAG  - tag to checkout of git (via ncurses-src.cmake)
#  NCURSES_TAR  - cache tar file name    (via ncurses-src.cmake)
#

#
# wide ncurses build: --enable-widec.  produces libncursesw.so.
#

umbrella_prebuilt_default(ncursesw TRY)
umbrella_prebuilt_check(ncursesw FILE ncursesw/ncurses.h)

if (NOT TARGET ncursesw)

#
# depends (we need ncurses ensure that we do not have builds of
# ncurses and ncursesw running in parallel, as the tic build step
# is not safe to run concurrently in both builds).
#
include (umbrella/ncurses)
include (umbrella/ncurses-src)

ExternalProject_Add (ncursesw DEPENDS ncurses-src ncurses
    DOWNLOAD_COMMAND ""
    SOURCE_DIR ${CMAKE_BINARY_DIR}/ncurses-src-prefix/src/ncurses-src
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
        ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
        --prefix=${CMAKE_INSTALL_PREFIX}
        --with-shared
        --enable-widec
        --without-debug
        --without-ada
        --enable-pc-files
        --with-pkg-config-libdir=${CMAKE_INSTALL_PREFIX}/lib/pkgconfig
    UPDATE_COMMAND "")

endif (NOT TARGET ncursesw)
