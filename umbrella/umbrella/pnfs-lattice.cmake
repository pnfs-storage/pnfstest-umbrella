#
# pnfs-lattice.cmake  umbrella for the pNFS MDS (pnfs-lattice)
# 08-Dec-2026  chuck@ece.cmu.edu
#

#
# config:
#  PNFSLATTICE_REPO - url of git repository
#  PNFSLATTICE_TAG  - tag to checkout of git
#  PNFSLATTICE_TAR  - cache tar file name (default should be ok)
#

#
# we support building with the DAOS backend.   we do not support
# building with the old RonDB backend.
#
#
# XXX: workarounds
#  - set CMAKE_C_FLAGS to -I install prefix include dir to work around
#    issues in installed ntirpc header files (#include "ntirpc/version.h"
#    in ntirpc's config.h)
#  - set CMAKE_EXE_LINKER_FLAGS to install prefix lib dir to work around
#    lattice linking to bare gssapi_krb5 instead of using either
#    find_library() or an imported target.
#

if (NOT TARGET pnfs-lattice)

include (umbrella/daos)
include (umbrella/ntirpc)

#
# umbrella option variables
#
umbrella_defineopt (PNFSLATTICE_REPO "https://github.com/PEAK-AIO/pnfs-lattice"
                    STRING "pnfs-lattice GIT repository")
umbrella_defineopt (PNFSLATTICE_TAG "main" STRING "pnfs-lattice GIT tag")
umbrella_defineopt (PNFSLATTICE_TAR "pnfs-lattice-${PNFSLATTICE_TAG}.tar.gz"
                    STRING "pnfs-lattice cache tar file")

#
# generate parts of the ExternalProject_Add args...
#
umbrella_download (PNFSLATTICE_DOWNLOAD pnfs-lattice ${PNFSLATTICE_TAR}
                   GIT_REPOSITORY ${PNFSLATTICE_REPO}
                   GIT_TAG ${PNFSLATTICE_TAG})
umbrella_patchcheck (PNFSLATTICE_PATCHCMD pnfs-lattice)

#
# create pnfs-lattice target
#
ExternalProject_Add (pnfs-lattice
    DEPENDS daos ntirpc
    ${PNFSLATTICE_DOWNLOAD} ${PNFSLATTICE_PATCHCMD}
    CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=${CMAKE_INSTALL_PREFIX}
               -DENABLE_DAOS=ON
               -DENABLE_RONDB=OFF
               -DCMAKE_C_FLAGS=-I${CMAKE_INSTALL_PREFIX}/include
               -DCMAKE_EXE_LINKER_FLAGS=-L${CMAKE_INSTALL_PREFIX}/lib
    CMAKE_CACHE_ARGS ${UMBRELLA_CMAKECACHE}
    UPDATE_COMMAND "")

endif (NOT TARGET pnfs-lattice)
