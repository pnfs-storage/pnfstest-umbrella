#
# go.cmake  umbrella for Go programming language toolchain
# 02-Dec-2026  chuck@ece.cmu.edu
#

#
# try for a prebuilt go compiler first.  you can disable this
# with GO_PREBUILT=OFF (e.g. if the prebuilt version is outdated).
# if we are not prebuilt and user has provided GO_VERSION we
# attempt to download+install a binary for the specified version
# from the official web site (this can also come from the umbrella
# cache directory).  if that fails, users should build go themselves
# (using the go 1.4 C bootstrap if necessary) and bring that in prebuilt.
#

umbrella_prebuilt_default (go TRY)
umbrella_prebuilt_check (go PROGRAM go)

if (NOT TARGET go)

#
# config:
#  GO_VERSION - version to install (required if not prebuilt!)
#               Example: umbrella_opt_default(GO_VERSION "1.22.10")
#
if (NOT DEFINED GO_VERSION OR GO_VERSION STREQUAL "")
    message(FATAL_ERROR "  no prebuilt 'go' and GO_VERSION not set.\n"
                        "  >> add prebuilt go or set GO_VERSION\n")
endif()

#
# map CMAKE_SYSTEM_PROCESSOR to Go's GOARCH naming
#
if (CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64")
    set (GO_ARCH "arm64")
elseif (CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|amd64")
    set (GO_ARCH "amd64")
elseif (CMAKE_SYSTEM_PROCESSOR MATCHES "i.86")
    set (GO_ARCH "386")
else ()
    message (FATAL_ERROR "  no binary support for ${CMAKE_SYSTEM_PROCESSOR}.\n"
                         "  Please install a prebuilt 'go' for this platform")
endif ()

string (TOLOWER "${CMAKE_SYSTEM_NAME}" GO_OS)
set (GO_TAR_NAME "go${GO_VERSION}.${GO_OS}-${GO_ARCH}.tar.gz")

umbrella_defineopt (GO_TAR "${GO_TAR_NAME}" STRING "Go cache tar file")
umbrella_download (GO_DOWNLOAD go ${GO_TAR}
                   URL "https://dl.google.com/go/${GO_TAR_NAME}")

#
# create go target.  Install tree as go-toolchain and symlink into
# our ${CMAKE_INSTALL_PREFIX}/bin directory.
#
ExternalProject_Add (go
    ${GO_DOWNLOAD}
    DOWNLOAD_NO_EXTRACT 1
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ""
    INSTALL_COMMAND rm -rf ${CMAKE_INSTALL_PREFIX}/go
        COMMAND mkdir -p ${CMAKE_INSTALL_PREFIX}
        COMMAND cd ${CMAKE_INSTALL_PREFIX} && tar xzf <DOWNLOADED_FILE>
        COMMAND mkdir -p ${CMAKE_INSTALL_PREFIX}/bin
        COMMAND cd ${CMAKE_INSTALL_PREFIX}/bin && ln -sf ../go/bin/go
        COMMAND cd ${CMAKE_INSTALL_PREFIX}/bin && ln -sf ../go/bin/gofmt
    UPDATE_COMMAND "")

endif (NOT TARGET go)
