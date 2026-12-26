#!/usr/bin/env bash
set -euo pipefail

: "${JOBS:=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)}"
: "${CROSS_COMPILE:=arm-linux-gnueabihf-}"
export PATH

command -v "${CROSS_COMPILE}gcc" >/dev/null || { echo "Missing ${CROSS_COMPILE}gcc" >&2; exit 2; }
command -v "${CROSS_COMPILE}g++" >/dev/null || { echo "Missing ${CROSS_COMPILE}g++" >&2; exit 2; }

# Clean first: miniupnpc's clean target removes its generated header.
make clean

# miniupnpcstrings.h is intentionally ignored by Git. Generate it AFTER
# cleaning, otherwise the clean step can delete it before compilation.
make -C core/deps/miniupnpc miniupnpcstrings.h
test -s core/deps/miniupnpc/miniupnpcstrings.h || {
  echo "Failed to generate core/deps/miniupnpc/miniupnpcstrings.h" >&2
  exit 3
}
make platform=classic_armv7_a7 \
  ARCH=arm \
  CC="${CROSS_COMPILE}gcc" CXX="${CROSS_COMPILE}g++" \
  AS="${CROSS_COMPILE}as" \
  HAVE_OPENMP=0 HAVE_LTCG=0 LOWEND_PROFILING=1 \
  FORCE_GLES=1 -j"${JOBS}"

file flycast_libretro.so
"${CROSS_COMPILE}readelf" -h flycast_libretro.so
"${CROSS_COMPILE}readelf" -A flycast_libretro.so
