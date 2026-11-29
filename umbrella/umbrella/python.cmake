#
# python.cmake  umbrella for python language
# 23-Nov-2026  chuck@ece.cmu.edu
#

#
# config:
#  PYTHON_REPO          - url of git repository
#  PYTHON_TAG           - tag to checkout of git
#  PYTHON_TAR           - cache tar file name (default should be ok)
#  PYTHON_OPTIMIZATIONS - build python with --enable-optimizations
#  SETUPTOOLS_REPO      - python setuptools repository
#  SETUPTOOLS_TAG       - setuptools tag to checkout of git
#  SETUPTOOLS_TAR       - setuptools cache tar file name
#

if (TARGET python)
    return()         # nothing to do, already established a python target
endif (TARGET python)

umbrella_prebuilt_default(python TRY)
umbrella_prebuilt_check(python PROGRAM python3)

if (TARGET python)   # can only be true if we are using a prebuilt target

    #
    # we are using the prebuilt python that was found with find_program()
    # (in umbrella_prebuilt_check) and saved in the cache variable
    # ${UMBRELLA_PREBUILT_CHECK_python}.  call out to python-mkwrapper.py
    # to generate a wrapper script for ${CMAKE_INSTALL_PREFIX}/bin/python3
    # that sets PYTHONPATH to include our prefix lib dirs and then execs
    # the prebuilt python binary.
    #
    # the wrapper script can be used with pip to install python scripts
    # that need to pull modules files from umbrella python dirs without
    # having to force users to set PYTHONPATH themselves (e.g. scons).
    #

    #
    # run python-mkwrapper.py with prebuilt python.  we set
    # DEB_PYTHON_INSTALL_LAYOUT=deb_system to ensure that ubuntu/debian
    # systems supress the 'local/' infix that they patched into their
    # python install.  this makes the path consistent across umbrella
    # installs and also with what pip will use when invoked via our wrapper
    # (which also sets this variable).
    #
    execute_process (
        COMMAND env DEB_PYTHON_INSTALL_LAYOUT=deb_system
                ${UMBRELLA_PREBUILT_CHECK_python}
                ${UMBRELLA_PREFIX}/umbrella/python-mkwrapper.py
                ${CMAKE_INSTALL_PREFIX}
                ${CMAKE_PREFIX_PATH}
        RESULT_VARIABLE _exitval)
    if (_exitval)
        message (FATAL_ERROR "python-mkwrapper.py failed (code ${_exitval})")
    endif ()

    return()         # with prebuilt python target
endif (TARGET python)

#
# we are building our own python from source.   unfortunately, setuptools
# has been unbundled from the main python distribution and we really want
# to build and install it along side of python.  we add an internal target
# that just downloads the source (or unpacks the cache tar file) and
# then we can install setup tools after the python install is done.
#

#
# umbrella option variables
#
umbrella_defineopt (PYTHON_REPO "https://github.com/python/cpython.git"
                    STRING "PYTHON GIT repository")
umbrella_defineopt (PYTHON_TAG "main" STRING "PYTHON GIT tag")
umbrella_defineopt (PYTHON_TAR "python-${PYTHON_TAG}.tar.gz"
                    STRING "PYTHON cache tar file")
umbrella_defineopt (PYTHON_OPTIMIZATIONS "ON" BOOL
                    "build python with --enable-optimizations")
umbrella_defineopt (SETUPTOOLS_REPO
                    "https://github.com/pypa/setuptools.git"
                    STRING "SETUPTOOLS GIT repository")
umbrella_defineopt (SETUPTOOLS_TAG "main" STRING "SETUPTOOLS GIT tag")
umbrella_defineopt (SETUPTOOLS_TAR "setuptools-${SETUPTOOLS_TAG}.tar.gz"
                    STRING "SETUPTOOLS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PYTHON_DOWNLOAD python ${PYTHON_TAR}
                   GIT_REPOSITORY ${PYTHON_REPO}
                   GIT_TAG ${PYTHON_TAG})
umbrella_patchcheck (PYTHON_PATCHCMD python)
umbrella_download (SETUPTOOLS_DOWNLOAD setuptools ${SETUPTOOLS_TAR}
                   GIT_REPOSITORY ${SETUPTOOLS_REPO}
                   GIT_TAG ${SETUPTOOLS_TAG})
umbrella_patchcheck (SETUPTOOLS_PATCHCMD setuptools)

#
# depends
#
include (umbrella/bzip2)
include (umbrella/libffi)
include (umbrella/mpdecimal)
include (umbrella/openssl)
include (umbrella/sqlite3)
include (umbrella/xz)
include (umbrella/zlib)

#
# build flags
#
unset(PYTHON_EXTRA_FLAGS)
if (PYTHON_OPTIMIZATIONS)
    list(APPEND PYTHON_EXTRA_FLAGS --enable-optimizations)
endif()

#
# create setuptools source code download target
#
ExternalProject_Add (setuptools
    ${SETUPTOOLS_DOWNLOAD} ${SETUPTOOLS_PATCHCMD}
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND ""
    UPDATE_COMMAND "")

#
# create python target
#
ExternalProject_Add (python DEPENDS bzip2 libffi mpdecimal openssl
                                     setuptools sqlite3 xz zlib
    ${PYTHON_DOWNLOAD} ${PYTHON_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      ${PYTHON_EXTRA_FLAGS}
                      --enable-shared
    INSTALL_COMMAND make install
    COMMAND <BINARY_DIR>/python -m ensurepip --upgrade --default-pip
    COMMAND <BINARY_DIR>/python -m pip install
            --prefix=${CMAKE_INSTALL_PREFIX}
            --no-user
            <SOURCE_DIR>/../../../setuptools-prefix/src/setuptools
    UPDATE_COMMAND "")
