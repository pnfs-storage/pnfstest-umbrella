#
# flit-core.cmake  umbrella for flit_core Python build backend
# 30-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  FLIT_CORE_REPO - url of git repository  (via flit-core-src.cmake)
#  FLIT_CORE_TAG  - tag to checkout of git (via flit-core-src.cmake)
#  FLIT_CORE_TAR  - cache tar file name    (via flit-core-src.cmake)
#

if (NOT TARGET flit-core)

#
# check for flit_core in system python using umbrella_prebuilt_pymod_check
#
include (umbrella/python)
umbrella_prebuilt_pymod_check(flit-core flit_core)

if (TARGET flit-core)
    return()   # flit-core is prebuilt or already established
endif()

#
# depends
#
include (umbrella/flit-core-src)   # handles cfg/download for us
include (umbrella/pip)

#
# create flit-core target
#
ExternalProject_Add (flit-core DEPENDS pip flit-core-src
    DOWNLOAD_COMMAND ""
    SOURCE_DIR
        ${CMAKE_BINARY_DIR}/flit-core-src-prefix/src/flit-core-src/flit_core
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ${UMBRELLA_ENV} python3 -m pip install
        --prefix=${CMAKE_INSTALL_PREFIX}
        --no-build-isolation --no-user --ignore-installed
        ${CMAKE_BINARY_DIR}/flit-core-src-prefix/src/flit-core-src/flit_core
    UPDATE_COMMAND "")

endif (NOT TARGET flit-core)
