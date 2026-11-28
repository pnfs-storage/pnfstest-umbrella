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
# create readline target
#
ExternalProject_Add (readline ${READLINE_DOWNLOAD} ${READLINE_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
    UPDATE_COMMAND "")

endif (NOT TARGET readline)
