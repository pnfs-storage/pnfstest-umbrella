#
# mpdecimal.cmake  umbrella for mpdecimal package
# 28-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  MPDECIMAL_BASEURL - base url of mpdecimal
#  MPDECIMAL_URLFILE - tar file within urldir
#  MPDECIMAL_URLMD5  - md5 of tar file
#

umbrella_prebuilt_default(mpdecimal TRY)
umbrella_prebuilt_check(mpdecimal FILE mpdecimal.h)

if (NOT TARGET mpdecimal)

#
# umbrella option variables
#
umbrella_defineopt (MPDECIMAL_BASEURL
    "https://www.bytereef.org/software/mpdecimal/releases"
    STRING "base url for mpdecimal")
umbrella_defineopt (MPDECIMAL_URLFILE "mpdecimal-4.0.1.tar.gz"
    STRING "mpdecimal tar file name")
umbrella_defineopt (MPDECIMAL_URLMD5 "3d4412579b1edc1047efab151889cca9"
    STRING "MD5 of tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (MPDECIMAL_DOWNLOAD mpdecimal ${MPDECIMAL_URLFILE}
    URL "${MPDECIMAL_BASEURL}/${MPDECIMAL_URLFILE}"
    URL_MD5 ${MPDECIMAL_URLMD5})
umbrella_patchcheck (MPDECIMAL_PATCHCMD mpdecimal)

#
# create mpdecimal target
#
ExternalProject_Add (mpdecimal ${MPDECIMAL_DOWNLOAD} ${MPDECIMAL_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      # XXX: libmpdec++.so build does not honor LDFLAGS
                      # so the rpath is incorrect.  no point building
                      # it until this is fixed...
                      --disable-cxx
                      --disable-static
    UPDATE_COMMAND "")

endif (NOT TARGET mpdecimal)
