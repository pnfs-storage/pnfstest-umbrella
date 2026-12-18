#
# daos.cmake  umbrella for DAOS distributed asynchronous object storage
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# DAOS uses scons for build, but it wraps scons with its own dependency
# management layer that intercepts and prevents us from directly setting
# standard scons variables such as CPPPATH and LIBPATH.  Normally we
# would use those variables to pass the UMBRELLA_PREFIX_PATH info down
# into the build (e.g. like we do with ${UMBRELLA_CPPFLAGS} and
# ${UMBRELLA_LDFLAGS} in autotools-based builds).  Instead the DAOS
# scons build provides the DAOS-specific ALT_PREFIX variable.
#
# The ALT_PREFIX variable can be populated with a colon-separated list
# of prefix directories that the DAOS build code will use to find
# most of the external packages it needs to build with.
#
# Unfortunately, not all external packages used by DAOS work with
# its ALT_PREFIX variable.  For example, the DAOS build assumes that
# an externally built libuuid is installed in a system directory and
# will not use ALT_PREFIX to find it.   We work around this problem
# by using the C_INCLUDE_PATH gcc/clang environment variable.  This
# variable is passed from our command line (using "env") directly
# through to gcc/clang without being touched by the DAOS scons build
# code.  C_INCLUDE_PATH contains a colon-separated list of additional
# "-I" dirs to add to the default compiler include path.
#
# misc build notes:
#
#  1. DAOS scons build blocks some standard environment variables
#     from being used in the build.  These include CPPFLAGS, LDFLAGS,
#     CXX, and CC (exception: go's C interoperability tool 'cgo'
#     uses CC -- if set -- to choose a compiler to use).  we
#     set CC to ${CMAKE_C_COMPILER} for the 'cgo' tool.
#
#  2. DAOS adds a scons variable called SCONS_ENV that controls what
#     environment variables are passed to child processes created with
#     fork.  if SCONS_ENV=minimal then only a minimal set of environment
#     variables are passed to child processes.   if SCONS_ENV=full then
#     all environment variables are passed to children.   the default
#     setting is SCONS_ENV=minimal, but we change it to SCONS_ENV=full
#     so that variables like C_INCLUDE_PATH are passed down. 
#  
#  3. for "configuration" we run a script daos-setup.sh that handles
#     the following:
#
#      - DAOS build hardwires the libdir to $PREFIX/lib64.  we do
#        a recurive sed to replace 'lib64' with 'lib' so that our
#        DAOS build match the rest of the umbrella (since a sed
#        is better than a big patch file).
#
#      - create a daos_spdk.pc that points at the correct umbrella dir
#
#  4. we setup GOTOOLCHAIN, GONOSUMDB, and GOPROXY so that an umbrella-
#     based cache build on a machine without internet access will work.
#
#  5. we let DAOS scons do the build and install in the same build step
#     rather than force another scons run.  so INSTALL_COMMAND is ""


#
# config:
#  DAOS_REPO   - url of git repository
#  DAOS_TAG    - tag to checkout of git
#  DAOS_TAR    - cache tar file name (default should be ok)
#  DAOS_NPROCS - max number of parallel scons jobs
#

if (NOT TARGET daos)

include (umbrella/argobots)
include (umbrella/capstone)
include (umbrella/cmocka)
include (umbrella/fused)
include (umbrella/go)
include (umbrella/hwloc)
include (umbrella/json-c)
include (umbrella/libaio)
include (umbrella/libnuma)
include (umbrella/libyaml)
include (umbrella/lz4)
include (umbrella/mercury)
include (umbrella/ofi)
include (umbrella/openssl)
include (umbrella/pciutils)
include (umbrella/pmdk)
include (umbrella/protobufc)
include (umbrella/python)
include (umbrella/scons)
include (umbrella/distro)
include (umbrella/spdk)
include (umbrella/ucx)

#
# umbrella option variables
#
umbrella_defineopt (DAOS_REPO "https://github.com/daos-stack/daos.git"
                    STRING "DAOS GIT repository")
umbrella_defineopt (DAOS_TAG "master" STRING "DAOS GIT tag")
umbrella_defineopt (DAOS_TAR "daos-${DAOS_TAG}.tar.gz"
                    STRING "DAOS cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (DAOS_DOWNLOAD daos ${DAOS_TAR}
                   GIT_REPOSITORY ${DAOS_REPO}
                   GIT_TAG ${DAOS_TAG})
umbrella_patchcheck (DAOS_PATCHCMD daos)

#
# scons does not link with "make -j" so we end up doing a serialized
# build by default.  maybe we should have a way to look for -j in
# MAKEFLAGS, but for now lets just query for the number of CPUs
# at config time and use that as the value for "scons -j" ... we'll
# put it in an option variable so the user can override.
#
include (ProcessorCount)
ProcessorCount (DAOS_NPROCS_DEFAULT)
if (DAOS_NPROCS_DEFAULT EQUAL 0)
    set (DAOS_NPROCS_DEFAULT 1)
endif ()
umbrella_defineopt (DAOS_NPROCS "${DAOS_NPROCS_DEFAULT}"
                    STRING "DAOS scons parallel jobs")

#
# we require python dev components.  if we are using a prebuilt
# python, ensure it has them or error out.
#
if (UMBRELLA_PREBUILT_CHECK_python AND NOT UMBRELLA_PYTHON_DEV)
    message (FATAL_ERROR "\n"
        "the prebuilt python is missing development files required by daos!\n"
        "either use your package manager to install them or set "
        "PYTHON_PREBUILT=OFF to have umbrella build a full python install\n")
endif ()

#
# set ALT_PREFIX to UMBRELLA_PREFIX_PATH with colon separation
#
set (DAOS_ALT_PREFIX ${UMBRELLA_PREFIX_PATH})
string (REPLACE ";" ":" DAOS_ALT_PREFIX "${DAOS_ALT_PREFIX}")

#
# set up DAOS_INCLUDE_PATH for use as gcc/clang $C_INCLUDE_PATH
#
unset (DAOS_INCLUDE_PATH_LIST)
foreach (p ${UMBRELLA_PREFIX_PATH})
    list (APPEND DAOS_INCLUDE_PATH_LIST "${p}/include")
endforeach ()
foreach (p ${CMAKE_INCLUDE_PATH})
    list (APPEND DAOS_INCLUDE_PATH_LIST "${p}")
endforeach ()
string (REPLACE ";" ":" DAOS_INCLUDE_PATH "${DAOS_INCLUDE_PATH_LIST}")

#
# try and map cmake build types to daos, falling back to release as default
#
if (CMAKE_BUILD_TYPE STREQUAL "Debug")
    set (DAOS_BUILD_TYPE "debug")
else ()
    set (DAOS_BUILD_TYPE "release")
endif ()

#
# create daos target.   we set BUILD_IN_SOURCE since the daos build
# makes its own 'build' directory under the top-level directory.
#
ExternalProject_Add (daos
    DEPENDS argobots capstone cmocka distro fused go hwloc json-c
            libaio libnuma libyaml lz4 mercury ofi openssl pciutils pmdk
            protobufc python scons spdk ucx
    ${DAOS_DOWNLOAD} ${DAOS_PATCHCMD}
    BUILD_IN_SOURCE 1
    CONFIGURE_COMMAND
        ${UMBRELLA_PREFIX}/umbrella/daos-setup.sh <SOURCE_DIR>
                                                  ${CMAKE_INSTALL_PREFIX}
    BUILD_COMMAND ${UMBRELLA_ENV}
                  "CC=${CMAKE_C_COMPILER}"
                  "C_INCLUDE_PATH=${DAOS_INCLUDE_PATH}"
                  "${UMBRELLA_PKGCFGPATH}"
                  "GOTOOLCHAIN=local"
                  "GONOSUMDB=*"
                  "GOPROXY=off"
                  scons -j ${DAOS_NPROCS}
                  PREFIX=${CMAKE_INSTALL_PREFIX}
                  ALT_PREFIX=${DAOS_ALT_PREFIX}
                  BUILD_TYPE=${DAOS_BUILD_TYPE}
                  SCONS_ENV=full
                  server client install
    INSTALL_COMMAND ${CMAKE_COMMAND} -E create_symlink
                ${CMAKE_INSTALL_PREFIX}/share/spdk
                ${CMAKE_INSTALL_PREFIX}/share/daos/spdk
    UPDATE_COMMAND "")

endif (NOT TARGET daos)
