#!/bin/sh
# Builds the core, the headless harness and a Lua interpreter, then runs the
# touch regression test. ROM zips are cached in $GW_ROM_CACHE (default
# tests/touch/cache). Extra arguments are game folders to test.
set -e

root=$(cd "$(dirname "$0")/../.." && pwd)
out="$root/tests/touch/build"
cache=${GW_ROM_CACHE:-$root/tests/touch/cache}
mkdir -p "$out" "$cache"

make -C "$root" -f Makefile.libretro -j"$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)"
${CC:-cc} -O2 -std=c99 -Wall -o "$out/harness" "$root/tests/touch/harness.c" -I"$root/src" -ldl
(cd "$root/lua/src" && ${CC:-cc} -O2 -w -DLUA_USE_POSIX -DLUA_COMPAT_5_2 -o "$out/lua" \
  lapi.c lcode.c lctype.c ldebug.c ldo.c ldump.c lfunc.c lgc.c llex.c lmem.c lobject.c \
  lopcodes.c lparser.c lstate.c lstring.c ltable.c ltm.c lundump.c lvm.c lzio.c lauxlib.c \
  lbaselib.c lbitlib.c lcorolib.c ldblib.c liolib.c lmathlib.c loslib.c lstrlib.c ltablib.c \
  lutf8lib.c loadlib.c linit.c lua.c -lm)

exec python3 "$root/tests/touch/touch_test.py" --core "$root/gw_libretro.so" \
  --harness "$out/harness" --lua "$out/lua" --cache "$cache" "$@"
