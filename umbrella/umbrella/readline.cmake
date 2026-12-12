#
# readline.cmake  umbrella for readline command line editor lib
# 23-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  READLINE_REPO - url of git repository
#  READLINE_TAG  - tag to checkout of git
#  READLINE_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(readline TRY)
umbrella_prebuilt_check(readline FILE readline/readline.h)

if (NOT TARGET readline)

#
# umbrella option variables
#
umbrella_defineopt (READLINE_REPO
                    "https://git.savannah.gnu.org/git/readline.git"
                    STRING "READLINE GIT repository")
umbrella_defineopt (READLINE_TAG "master" STRING "READLINE GIT tag")
umbrella_defineopt (READLINE_TAR "readline-${READLINE_TAG}.tar.gz"
                    STRING "READLINE cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (READLINE_DOWNLOAD readline ${READLINE_TAR}
                   GIT_REPOSITORY ${READLINE_REPO}
                   GIT_TAG ${READLINE_TAG})
umbrella_patchcheck (READLINE_PATCHCMD readline)

#
# readline's build scripts generate a library with unresolved/undefined
# symbols for the terminal library.  the build expects you to provide
# a '-l' lib flag that links to your local terminal library on the
# build command line in the "SHLIB_LIBS" variable (so that it can
# add a dependency to it when the readline shared lib is created).
# failure to provide a valid SHLIB_LIBS value may result in it creating
# a readline lib that causes undefined symbol errors at link time.
#
# to avoid this, we need to determine a valid setting for SHLIB_LIBS.
# if we are building our own ncurses then the value will always be
# -ltinfo.   otherwise if we are using a prebuilt curses lib we
# repliate the BASH_CHECK_LIB_TERMCAP test from readline autoconfig
# scripts with find_library() to try and figure out the value.
#
include (umbrella/ncurses)
if (UMBRELLA_PREBUILT_CHECK_ncurses)
    # ncurses is prebuilt, probe for the terminal lib
    find_library (READLINE_TERMLIB NAMES termcap tinfo curses ncursesw ncurses
                  HINTS ${CMAKE_INSTALL_PREFIX}/lib)
    if (READLINE_TERMLIB)
        get_filename_component (_rl_tlib_name ${READLINE_TERMLIB} NAME_WE)
        string (REGEX REPLACE "^lib" "" _rl_tlib_name ${_rl_tlib_name})
        set (READLINE_SHLIB_LIBS "-l${_rl_tlib_name}")
        message (STATUS
            "readline: terminal lib ${READLINE_SHLIB_LIBS} (prebuilt ncurses)")
    else ()
        message (WARNING "readline: no terminal lib found, SHLIB_LIBS is empty")
        set (READLINE_SHLIB_LIBS "")
    endif ()
else ()
    # we are building ncurses ourselves (narrow build, --with-termlib)
    # which always produces libtinfo.so
    set (READLINE_SHLIB_LIBS "-ltinfo")
    message (STATUS "readline: terminal lib -ltinfo (via ncurses)")
endif ()

#
# create readline target
#
ExternalProject_Add (readline DEPENDS ncurses
    ${READLINE_DOWNLOAD} ${READLINE_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
    BUILD_COMMAND make SHLIB_LIBS=${READLINE_SHLIB_LIBS}
    UPDATE_COMMAND "")

endif (NOT TARGET readline)
