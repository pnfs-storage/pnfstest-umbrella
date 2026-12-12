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
#

if (TARGET python)
    return()         # nothing to do, already established a python target
endif (TARGET python)

umbrella_prebuilt_default(python TRY)
umbrella_prebuilt_check(python PROGRAM python3)

#
# umbrella_prebuilt_pymod_check: check if we are using a prebuilt
# python and it includes the given module.   if this is true we
# create a prebuilt target for the module.  otherwise should try
# to build it.  used to help bootstrap pip, filt-core, and setuptools.
#
function (umbrella_prebuilt_pymod_check target module)
    if (NOT UMBRELLA_PREBUILT_CHECK_python)
        return()    # not using prebuilt python, so no prebuilt modules
    endif()

    # probe prebuilt python for the module
    execute_process(
        COMMAND ${UMBRELLA_PREBUILT_CHECK_python} -c "import ${module}"
        RESULT_VARIABLE _result
        OUTPUT_QUIET ERROR_QUIET)

    if (_result EQUAL 0)
        umbrella_prebuilt_check(${target})
    else()
        message(STATUS "  No prebuilt ${target} target - will try to build it")
    endif()
endfunction()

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
    # systems supress the 'local/' hack that they patched into their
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
# build python from source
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

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PYTHON_DOWNLOAD python ${PYTHON_TAR}
                   GIT_REPOSITORY ${PYTHON_REPO}
                   GIT_TAG ${PYTHON_TAG})
umbrella_patchcheck (PYTHON_PATCHCMD python)

#
# depends
#
include (umbrella/bzip2)
include (umbrella/libffi)
include (umbrella/mpdecimal)
include (umbrella/ncursesw)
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
# create python target.  ensurepip installs pip into the built python,
# so pip.cmake can mark pip as prebuilt when python is source-built.
# setuptools, flit-core etc. are handled by their own cmake files via pip.
#
ExternalProject_Add (python DEPENDS bzip2 libffi mpdecimal ncursesw openssl
                                     sqlite3 xz zlib
    ${PYTHON_DOWNLOAD} ${PYTHON_PATCHCMD}
    CONFIGURE_COMMAND <SOURCE_DIR>/configure ${UMBRELLA_COMP}
                      ${UMBRELLA_CPPFLAGS} ${UMBRELLA_LDFLAGS}
                      --prefix=${CMAKE_INSTALL_PREFIX}
                      ${PYTHON_EXTRA_FLAGS}
                      --enable-shared
    INSTALL_COMMAND make install
    COMMAND ${UMBRELLA_ENV} python3 -m ensurepip --upgrade --default-pip
    UPDATE_COMMAND "")
