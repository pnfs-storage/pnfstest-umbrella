#
# protobufc.cmake  umbrella for protobuf-c library
# 29-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  PROTOBUFC_REPO - url of git repository
#  PROTOBUFC_TAG  - tag to checkout of git
#  PROTOBUFC_TAR  - cache tar file name (default should be ok)
#

umbrella_prebuilt_default(protobufc TRY)
umbrella_prebuilt_check(protobufc FILE protobuf-c/protobuf-c.h)

if (NOT TARGET protobufc)

#
# umbrella option variables
#
umbrella_defineopt (PROTOBUFC_REPO
                    "https://github.com/protobuf-c/protobuf-c.git"
                    STRING "PROTOBUFC GIT repository")
umbrella_defineopt (PROTOBUFC_TAG "master" STRING "PROTOBUFC GIT tag")
umbrella_defineopt (PROTOBUFC_TAR "protobufc-${PROTOBUFC_TAG}.tar.gz"
                    STRING "PROTOBUFC cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PROTOBUFC_DOWNLOAD protobufc ${PROTOBUFC_TAR}
                   GIT_REPOSITORY ${PROTOBUFC_REPO}
                   GIT_TAG ${PROTOBUFC_TAG})
umbrella_patchcheck (PROTOBUFC_PATCHCMD protobufc)

#
# create protobufc target.  use --disable-protoc to avoid a
# dependency on the full C++ protobuf library.  (we can add
# additional packages for that...)
#
ExternalProject_Add (protobufc ${PROTOBUFC_DOWNLOAD} ${PROTOBUFC_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      --enable-shared
                      --disable-protoc
    UPDATE_COMMAND "")

ExternalProject_Add_Step (protobufc prepare
    COMMAND ${UMBRELLA_PREFIX}/ensure-autogen <SOURCE_DIR>/autogen.sh
    COMMENT "preparing source for configure"
    DEPENDEES update
    DEPENDERS configure
    WORKING_DIRECTORY <SOURCE_DIR>)

endif (NOT TARGET protobufc)
