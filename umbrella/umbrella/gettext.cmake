#
# gettext.cmake  umbrella for GNU gettext (provides autopoint)
# 16-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  GETTEXT_BASEURL - base url of gettext
#  GETTEXT_URLFILE - tar file within urldir
#  GETTEXT_URLMD5  - md5 of tar file
#
# note: we use --disable-java and --disable-native-java to avoid
# needing a JDK.  --disable-libasprintf avoids a C++ dependency.
# the key output for umbrella is autopoint (in bin/) and the
# autoconf m4 macros (in share/aclocal/).
#

umbrella_prebuilt_default (gettext TRY)
umbrella_prebuilt_check (gettext PROGRAM autopoint)

if (NOT TARGET gettext)

#
# umbrella option variables
#
umbrella_defineopt (GETTEXT_BASEURL
    "https://ftp.gnu.org/gnu/gettext" STRING "base url for gettext")
umbrella_defineopt (GETTEXT_URLFILE "gettext-1.0.tar.gz"
    STRING "gettext tar file name")
umbrella_defineopt (GETTEXT_URLMD5 "4ba57b13fc49183a9b8ef6a691571a90"
    STRING "MD5 of tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (GETTEXT_DOWNLOAD gettext ${GETTEXT_URLFILE}
    URL "${GETTEXT_BASEURL}/${GETTEXT_URLFILE}"
    URL_MD5 ${GETTEXT_URLMD5})
umbrella_patchcheck (GETTEXT_PATCHCMD gettext)

#
# create gettext target
#
ExternalProject_Add (gettext ${GETTEXT_DOWNLOAD} ${GETTEXT_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --disable-java
                      --disable-native-java
                      --disable-libasprintf
                      --disable-openmp
    UPDATE_COMMAND "")

endif (NOT TARGET gettext)
