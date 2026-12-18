#!/bin/sh
#
# preflight-check.sh  check and advise user on baseline assumptions
# 15-Dec-2026  chuck@ece.cmu.edu
#

echo ""
echo "preflight check for pnfstest-umbrella"
echo ""

#
# set config variables and source the generic preflight check script
#

PREFLIGHT_MIN_CMAKE=3.6
PREFLIGHT_MIN_AUTOCONF=2.71
PREFLIGHT_MIN_GO=1.21              # daos would prefer 1.25
PREFLIGHT_NEED_AUTOPOINT=yes       # uuidlib requires it
PREFLIGHT_NEED_PYTHON_DEV=yes      # daos needs to link to python

PREFLIGHT_SOURCED=1
PREFLIGHT_UMBRELLADIR="$(dirname "$0")/umbrella"

. "$PREFLIGHT_UMBRELLADIR/preflight"

#
# project-specific checks (require system packages, no umbrella bootstrap)
#
echo ""
echo "--- system libraries ---"

# libudev is required by ndctl (a daos dependency).  it is part of
# systemd and cannot be built standalone, so root access is required.
if pkg-config --exists libudev 2>/dev/null; then
    echo "OK:      libudev"
else
    echo "MISSING: libudev (required by ndctl/daos)"
    echo "         fix: install libsystemd-dev (apt), systemd-devel (dnf)"
    echo "         note: root access required, no umbrella bootstrap available"
    PREFLIGHT_FAILED=$((${PREFLIGHT_FAILED:-0} + 1))
fi
echo ""

if [ "${PREFLIGHT_FAILED:-0}" -gt 0 ]; then
    echo "preflight-check.sh: $PREFLIGHT_FAILED issue(s) found"
    echo "please resolve before building"
    exit 1
fi
echo "preflight-check.sh: all checks passed"

exit 0
