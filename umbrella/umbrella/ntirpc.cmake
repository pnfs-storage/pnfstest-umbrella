#
# ntirpc.cmake  umbrella for NFS-Ganesha TI-RPC library
# 08-Dec-2026  chuck@ece.cmu.edu
#

#
# XXX: currently hardwired to USE_GSS (from krb5).
#      what about USE_TLS, USE_OPENSSL, USE_GNUTLS ?
#

#
# config:
#  NTIRPC_REPO - url of git repository
#  NTIRPC_TAG  - tag to checkout of git
#  NTIRPC_TAR  - cache tar file name (default should be ok)
#  NTIRPC_RDMA - enable RDMA transport usinhg rdma-core
#

if (NOT TARGET ntirpc)

include (umbrella/krb5)
include (umbrella/jemalloc)
include (umbrella/liburcu)

#
# umbrella option variables
#
umbrella_defineopt (NTIRPC_REPO "https://github.com/nfs-ganesha/ntirpc"
                    STRING "NTIRPC GIT repository")
umbrella_defineopt (NTIRPC_TAG "next" STRING "NTIRPC GIT tag")
umbrella_defineopt (NTIRPC_TAR "ntirpc-${NTIRPC_TAG}.tar.gz"
                    STRING "NTIRPC cache tar file")
umbrella_defineopt (NTIRPC_RDMA "OFF" BOOL
                    "Enable RDMA transport support in ntirpc")

unset(NTIRPC_DEPS)
if (NTIRPC_RDMA)
    include (umbrella/rdma-core)
    list(APPEND NTIRPC_DEPS rdma-core)
endif ()

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (NTIRPC_DOWNLOAD ntirpc ${NTIRPC_TAR}
                   GIT_REPOSITORY ${NTIRPC_REPO}
                   GIT_TAG ${NTIRPC_TAG})
umbrella_patchcheck (NTIRPC_PATCHCMD ntirpc)

#
# create ntirpc target
#
ExternalProject_Add (ntirpc
    DEPENDS krb5 jemalloc liburcu ${NTIRPC_DEPS}
    ${NTIRPC_DOWNLOAD} ${NTIRPC_PATCHCMD}
    CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=${CMAKE_INSTALL_PREFIX}
               -DUSE_GSS=ON
               -DUSE_RPC_RDMA=${NTIRPC_RDMA}
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET ntirpc)
