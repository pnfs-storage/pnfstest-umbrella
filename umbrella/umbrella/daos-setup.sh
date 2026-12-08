#!/bin/sh -e
#
# daos-setup.sh  setup for DAOS build
# 01-Dec-2026  chuck@ece.cmu.edu
#

#
# we handle all the shell setup code for DAOS here (requires less
# quoting and is more readable than doing /bin/sh code in a cmake file).
#

if [ $# -ne 2 ]; then
    echo "usage: daos-setup.sh source_dir install_prefix" >&2
    exit 1
fi

source_dir="$1"
install_prefix="$2"

if [ ! -d "$source_dir" ]; then
    echo "bad directory $source_dir" >&2
    exit 1
fi

#
# DAOS hardwires libdir name to 'lib64' ... we sed s/lib64/lib/ the source
# tree so that it matches the standard used by umbrella builds.
#

find "${source_dir}" -type f -a \( -name 'SCons*' -o -name '*.py' \) \
    -exec sed -i 's|$PREFIX/lib64|$PREFIX/lib|g' {} \;

sed -i \
    "s|path.join(\"\$PREFIX\", 'lib64')|path.join(\"\$PREFIX\", 'lib')|g" \
    "${source_dir}/src/client/dfuse/SConscript"

#
# generate our own daos_spdk.pc that points at the correct umbrella dir
#
mkdir -p "${install_prefix}/lib/pkgconfig"

cat > "${install_prefix}/lib/pkgconfig/daos_spdk.pc" << EOF
prefix=${install_prefix}
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: daos_spdk
Description: DAOS SPDK shim (umbrella install)
URL: https://spdk.io
Version: 1.0.0
Requires:
Cflags: -I\${includedir}
Libs: -L\${libdir} -Wl,-rpath-link=\${libdir}
EOF

exit 0
