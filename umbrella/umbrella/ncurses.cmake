#
# ncurses.cmake  umbrella for ncurses terminal library (narrow build)
# 11-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  NCURSES_REPO - url of git repository  (via ncurses-src.cmake)
#  NCURSES_TAG  - tag to checkout of git (via ncurses-src.cmake)
#  NCURSES_TAR  - cache tar file name    (via ncurses-src.cmake)
#

#
# narrow ncurses build: no --enable-widec.  produces libncurses.so and
# libtinfo.so (without 'w' suffix).
#

umbrella_prebuilt_default(ncurses TRY)
umbrella_prebuilt_check(ncurses FILE curses.h)

if (NOT TARGET ncurses)

include (umbrella/ncurses-src)

ExternalProject_Add (ncurses DEPENDS ncurses-src
    DOWNLOAD_COMMAND ""
    SOURCE_DIR ${CMAKE_BINARY_DIR}/ncurses-src-prefix/src/ncurses-src
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
        ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
        --prefix=${CMAKE_INSTALL_PREFIX}
        --with-shared
        --with-termlib
        --without-debug
        --without-ada
        --enable-pc-files
        --with-pkg-config-libdir=${CMAKE_INSTALL_PREFIX}/lib/pkgconfig
    INSTALL_COMMAND make install
        COMMAND ${CMAKE_COMMAND} -E create_symlink
            ${CMAKE_INSTALL_PREFIX}/include/ncurses/curses.h
            ${CMAKE_INSTALL_PREFIX}/include/curses.h
        COMMAND ${CMAKE_COMMAND} -E create_symlink
            ${CMAKE_INSTALL_PREFIX}/include/ncurses/ncurses.h
            ${CMAKE_INSTALL_PREFIX}/include/ncurses.h
        COMMAND ${CMAKE_COMMAND} -E create_symlink
            ${CMAKE_INSTALL_PREFIX}/include/ncurses/term.h
            ${CMAKE_INSTALL_PREFIX}/include/term.h
    UPDATE_COMMAND "")

endif (NOT TARGET ncurses)
