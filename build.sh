#!/usr/bin/env bash
set -euo pipefail
src=$(realpath "$1")
out=$(realpath "$2")
CC=$(realpath -s "$(command -v "$3")")
AR=$(realpath -s "$(command -v "$4")")
export CC AR
shift 4
gmp=$(realpath "$1")
shift
export CFLAGS="$* -std=gnu17 -fPIC"
export LD_LIBRARY_PATH="$gmp/lib"
cd "$BUCK_SCRATCH_PATH"
"$src/configure" --prefix=/usr --with-gmp="$gmp" --enable-shared --enable-static --with-pic
# Keep $ORIGIN literal through Make and the shell so the loader finds
# the sibling DSO even when --as-needed drops it from the executable.
printf '%s\n' '-rpath' '$ORIGIN' > runpath.rsp
make -s -C src -j6 LIBMPFR_LDFLAGS="-Wl,@$PWD/runpath.rsp"
mkdir -p "$out"/{include,internal,lib}
cp "$src"/src/{mpfr,mpf2mpfr}.h "$out/include/"
cp src/mparam.h "$out/internal/"
cp -L src/.libs/libmpfr.a src/.libs/libmpfr.so.6 "$out/lib/"
# Use the same feature probes for the upstream test harness as for MPFR.
sed -n '/^\/\* confdefs.h \*\//,$ { /^#define /p; }' config.log > "$out/internal/config.h"
test -s "$out/internal/config.h"
