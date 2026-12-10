#
# flit-core-src.cmake  download flit-core source without installing
# 09-Dec-2026  chuck@ece.cmu.edu
#

#
# the flit-core-src is shared by pip.cmake (to bootstrap pip) and
# flit-core.cmake (to install flit-core).
#

if (NOT TARGET flit-core-src)

umbrella_defineopt (FLIT_CORE_REPO "https://github.com/pypa/flit.git"
                    STRING "FLIT_CORE GIT repository")
umbrella_defineopt (FLIT_CORE_TAG "main" STRING "FLIT_CORE GIT tag")
umbrella_defineopt (FLIT_CORE_TAR "flit-core-${FLIT_CORE_TAG}.tar.gz"
                    STRING "FLIT_CORE cache tar file")

umbrella_download (FLIT_CORE_SRC_DOWNLOAD flit-core-src ${FLIT_CORE_TAR}
                   GIT_REPOSITORY ${FLIT_CORE_REPO}
                   GIT_TAG ${FLIT_CORE_TAG})
umbrella_patchcheck (FLIT_CORE_SRC_PATCHCMD flit-core-src)

ExternalProject_Add (flit-core-src
    ${FLIT_CORE_SRC_DOWNLOAD} ${FLIT_CORE_SRC_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ""
    UPDATE_COMMAND "")

endif (NOT TARGET flit-core-src)
