#!/bin/bash
# Check the checks: each must pass good code and fail code with the fault
# it looks for. If this passes, a check that passes means something.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/../env.sh"
command -v $RISCOS_HOST-gcc >/dev/null || { echo "no toolchain in $RISCOS_TOOLCHAIN" >&2; exit 1; }
S=$HERE/selftest; OUT=$S/out; mkdir -p "$OUT"
CC="$RISCOS_HOST-gcc -O2 -mfloat-abi=hard"
fails=0
expect() {  # status what command...
  local want=$1 what=$2; shift 2
  ( "$@" >"$OUT/last.log" 2>&1; exit $? ) 2>/dev/null; local got=$?
  if [ "$got" = "$want" ]; then echo "ok   $what"
  else echo "FAIL $what: exit $got, expected $want"; cat "$OUT/last.log"; fails=$((fails+1)); fi
}
$CC -mfpu=vfpv3 -fstack-clash-protection -static -o "$OUT/probed" "$S/bigframe.c"
$CC -mfpu=vfpv3 -fno-stack-clash-protection -static -o "$OUT/unprobed" "$S/bigframe.c"
$CC -mfpu=vfpv3 -c -o "$OUT/fma3.o" "$S/fma.c"
$CC -mfpu=vfpv4 -c -o "$OUT/fma4.o" "$S/fma.c"
expect 0 "stack probes: probed 16 KB frame passes (and the whole C library too)" \
  python3 "$HERE/check-stack-probes.py" "$OUT/probed"
expect 1 "stack probes: unprobed 16 KB frame fails" python3 "$HERE/check-stack-probes.py" "$OUT/unprobed"
expect 0 "FPU: VFPv3 code passes"   "$HERE/check-fpu.sh" "$OUT/fma3.o"
expect 1 "FPU: VFPv4 code fails"    "$HERE/check-fpu.sh" "$OUT/fma4.o"
expect 0 "FPU: the toolchain's own libraries are VFPv3" "$HERE/check-fpu.sh" \
  "$RISCOS_TOOLCHAIN"/arm-riscos-gnueabihf/lib/libunixlib.a \
  "$RISCOS_TOOLCHAIN"/arm-riscos-gnueabihf/lib/libstdc++.a \
  "$($CC -print-libgcc-file-name)"
expect 0 "FPU: an unstripped VFPv3 program passes" "$HERE/check-fpu.sh" "$OUT/probed"
$RISCOS_HOST-strip -o "$OUT/probed.stripped" "$OUT/probed"
expect 2 "FPU: a stripped program is refused (its data would read as code)" \
  "$HERE/check-fpu.sh" "$OUT/probed.stripped"
$CC -mfpu=vfpv3 -fstack-clash-protection -o "$OUT/nostatic" "$S/bigframe.c"
expect 0 "static: a link without -static is static" "$HERE/check-static.sh" "$OUT/nostatic"
expect 0 "static: the toolchain has no shared target libraries (beside the mixed stand-ins)" \
  sh -c "! find '$RISCOS_TOOLCHAIN/arm-riscos-gnueabihf/lib' '$RISCOS_TOOLCHAIN/lib/gcc/arm-riscos-gnueabihf' \( -path '*/plugin' -o -path '*/mixed-stubs' \) -prune -o -name '*.so*' -print | grep -q ."
$CC -mfpu=vfpv3 -fPIC -shared -nostdlib -o "$OUT/shared.so" "$S/fma.c"
expect 1 "static: a shared object is reported" "$HERE/check-static.sh" "$OUT/shared.so"
printf 'struct S { S(); ~S(); };\nS::S() {}\nS::~S() {}\nstatic S s;\nint f(void) { return 1; }\n' > "$OUT/cxxstatic.cc"
expect 0 "mixed: a C++ library with a static object links with -shared -nodefaultlibs, and passes" \
  sh -c "$RISCOS_HOST-g++ -mfpu=vfpv3 -mfloat-abi=hard -fPIC -shared -nodefaultlibs -Wl,-soname,libcs.so.1 -o '$OUT/libcs.so' '$OUT/cxxstatic.cc' -lgcc && '$HERE/check-shared-lib.sh' '$OUT/libcs.so'"
expect 0 "UnixLib: a linked program is consistent" "$HERE/check-unixlib.sh" "$OUT/probed"
expect 1 "UnixLib: the same program fails against the old 472-byte block" \
  env TICKER_BLOCK=472 "$HERE/check-unixlib.sh" "$OUT/probed"
expect 0 "UnixLib: the check needs no gawk" \
  sh -c "! grep -q strtonum '$HERE/check-unixlib.sh'"
expect 0 "toolchain: any .la files name where it is (libtool links of C++ work; the tarballs have none)" \
  "$HERE/../toolchain/relocate.sh" --check
printf '#include <dlfcn.h>\n#include <stdio.h>\nint main(void){void *h=dlopen("x.so",RTLD_NOW); if(!h) puts(dlerror()); return h!=0;}\n' > "$OUT/dl.c"
expect 0 "toolchain: a program linking -ldl links (the libdl stub), and passes every check" \
  sh -c "$CC -mfpu=vfpv3 -fstack-clash-protection -static -o '$OUT/dl' '$OUT/dl.c' -ldl && '$HERE/check-all.sh' '$OUT/dl'"
expect 0 "toolchain: the libdl.a installed is the current one (looks names up in mixed programs)" \
  sh -c "$RISCOS_HOST-nm '$RISCOS_TOOLCHAIN/arm-riscos-gnueabihf/lib/libdl.a' | grep -qw global_scope"
printf '#include <dlfcn.h>\nint f(int x){return x;}\nint main(void){void *h=dlopen(0,RTLD_NOW); int (*g)(int)=(int(*)(int))dlsym(h,"cs"); return g==0;}\n' > "$OUT/dlmix.c"
expect 0 "mixed: a program using dlsym on itself links with -ldl and passes every check" \
  sh -c "$CC -mfpu=vfpv3 -mfloat-abi=hard -fstack-clash-protection -rdynamic -o '$OUT/dlmix' '$OUT/dlmix.c' -L'$OUT' -l:libcs.so -ldl && '$HERE/check-all.sh' '$OUT/dlmix'"
printf '#include <semaphore.h>\n#include <time.h>\nint main(void){sem_t s; struct timespec t={0,0}; sem_init(&s,0,1); return sem_timedwait(&s,&t);}\n' > "$OUT/sem.c"
expect 0 "UnixLib 5.0.3.6: sem_timedwait is declared and links" \
  sh -c "$CC -mfpu=vfpv3 -fstack-clash-protection -static -Wall -Werror -o '$OUT/sem' '$OUT/sem.c' -lpthread"
printf '#ifndef _REENTRANT\n#error no _REENTRANT\n#endif\n#include <pthread.h>\nstatic void *f(void *a){return a;}\nint main(void){pthread_t t; pthread_create(&t,0,f,0); return pthread_join(t,0);}\n' > "$OUT/pth.c"
expect 0 "toolchain 1.11: -pthread compiles and links, as on Linux" \
  sh -c "$CC -mfpu=vfpv3 -fstack-clash-protection -pthread -o '$OUT/pth' '$OUT/pth.c' && '$HERE/check-all.sh' '$OUT/pth'"
expect 0 "PThreadTicker 0.03 or later is in the toolchain" \
  sh -c "strings -a '$RISCOS_TOOLCHAIN/riscos/PThrTicker,ffa' | grep -qE 'PThreadTicker.0\.0[3-9]'"
$CC -mfpu=vfpv3 -fstack-clash-protection -static -D_FILE_OFFSET_BITS=64 -o "$OUT/largefile" "$S/largefile.c"
expect 0 "UnixLib 5.0.2: -D_FILE_OFFSET_BITS=64 programs use the 64-bit calls" \
  sh -c "$RISCOS_HOST-nm '$OUT/largefile' | grep -q ' T __unixlib_fstat64\$' && $RISCOS_HOST-nm '$OUT/largefile' | grep -q ' T lseek64\$'"
printf '#include <string.h>\nsize_t strcspn(const char *s, const char *r) { return 0; }\n' > "$OUT/clash.c"
$CC -mfpu=vfpv3 -fPIC -shared -nodefaultlibs -Wl,-soname,libclash.so.1 -o "$OUT/libclash.so" "$OUT/clash.c"
expect 0 "shared lib: its own copy of a UnixLib function is warned about" \
  sh -c "'$HERE/check-shared-lib.sh' '$OUT/libclash.so' 2>&1 | grep -q 'WARNING: .* exports its own strcspn'"
mkdir -p "$OUT/pk1" "$OUT/pk2" "$OUT/pk3"
printf 'char *f(char *s) { return s; }\n' > "$OUT/pk1.c"
printf '#include <string.h>\nunsigned f(char *s) { return strcspn(s, "x"); }\n' > "$OUT/pk2.c"
printf 'extern int program_only(void);\nint f(void) { return program_only(); }\n' > "$OUT/pk3.c"
for n in 1 2 3; do $CC -mfpu=vfpv3 -fPIC -shared -nodefaultlibs -Wl,-soname,libpk.so.1 -o "$OUT/pk$n/libpk.so.1" "$OUT/pk$n.c"; done
expect 0 "pack imports: saved" "$HERE/check-pack-imports.sh" --save "$OUT/pklists" "$OUT/pk1"
expect 0 "pack imports: a new UnixLib name is only a note" "$HERE/check-pack-imports.sh" "$OUT/pklists" "$OUT/pk2"
expect 1 "pack imports: a new name from outside UnixLib is reported" "$HERE/check-pack-imports.sh" "$OUT/pklists" "$OUT/pk3"
expect 1 "unaligned: the bad cast is reported" "$HERE/check-unaligned.sh" "$S/castalign.c"
printf '%s\n' '# checked by hand' 'castalign\.c:.*uint32_t bad \(' > "$OUT/safe.txt"
expect 0 "unaligned: a safe list hides it" "$HERE/check-unaligned.sh" -s "$OUT/safe.txt" "$S/castalign.c"
$CC -c -o "$OUT/misaligned.o" "$S/misaligned.s"
$CC -mfpu=vfpv3 -static -o "$OUT/usebad" "$OUT/misaligned.o" "$S/usebad.c"
expect 1 "data alignment: a word at an odd address in a program is reported" \
  python3 "$HERE/check-data-align.py" "$OUT/usebad"
expect 0 "data alignment: a C program is aligned" python3 "$HERE/check-data-align.py" "$OUT/probed"
expect 1 "data alignment: a byte-aligned data section in an object is reported" \
  python3 "$HERE/check-data-align.py" "$OUT/misaligned.o"
expect 0 "data alignment: --fix raises its alignment" \
  sh -c "python3 '$HERE/check-data-align.py' --fix '$OUT/misaligned.o' '$OUT/fixed.o' && python3 '$HERE/check-data-align.py' '$OUT/fixed.o'"
expect 0 "data alignment: the toolchain's UnixLib and start files (1.12 and earlier fail)" \
  python3 "$HERE/check-data-align.py" "$RISCOS_TOOLCHAIN/$RISCOS_HOST/lib/libunixlib.a" \
    "$RISCOS_TOOLCHAIN/$RISCOS_HOST/lib/crt0.o" "$RISCOS_TOOLCHAIN/$RISCOS_HOST/lib/gcrt0.o"
if grep -q __errno_location "$RISCOS_TOOLCHAIN/$RISCOS_HOST/include/errno.h"; then
  printf 'extern int errno;\nint f(void) { return errno; }\n' > "$OUT/olderrno.c"
  printf '#include <errno.h>\nint f(void) { return errno; }\n' > "$OUT/newerrno.c"
  $CC -c -o "$OUT/olderrno.o" "$OUT/olderrno.c" && $CC -c -o "$OUT/newerrno.o" "$OUT/newerrno.c"
  expect 1 "errno: code that reads the global errno (old headers) is reported" "$HERE/check-old-errno.sh" "$OUT/olderrno.o"
  expect 0 "errno: code built with this toolchain's <errno.h> passes" "$HERE/check-old-errno.sh" "$OUT/newerrno.o"
fi
expect 0 "errno: no library in the toolchain reads the global errno (UnixLib 5.0.3.13 and later)" \
  "$HERE/check-old-errno.sh"
printf 'int ct_ran;\nvoid __attribute__ ((constructor)) ct_global (void) { ct_ran = 1; }\n' > "$OUT/gctor.c"
$CC -mfpu=vfpv3 -fPIC -c -o "$OUT/gctor.o" "$OUT/gctor.c"
$CC -shared -nodefaultlibs -Wl,-soname,libgctor.so.1 -o "$OUT/libgctor-plain.so" "$OUT/gctor.o" -lgcc
$CC -shared -nodefaultlibs -Wl,-Bsymbolic-functions -Wl,-soname,libgctor.so.1 -o "$OUT/libgctor.so" "$OUT/gctor.o" -lgcc
expect 1 "shared library: a global constructor RISC OS's loader wouldn't run is reported" \
  "$HERE/check-shared-lib.sh" "$OUT/libgctor-plain.so"
expect 0 "shared library: with -Bsymbolic-functions (RISCOS_SO_LDFLAGS, 1.15-mwc3) it runs, and passes" \
  "$HERE/check-shared-lib.sh" "$OUT/libgctor.so"
if command -v $RISCOS_HOST-gfortran >/dev/null; then
  printf 'program f\n  complex(8) :: z\n  z = exp((0d0, 1d0))\n  write (*, "(F8.5)") abs(z)\nend program f\n' > "$OUT/f.f90"
  expect 0 "Fortran (1.15-mwc3): gfortran links a static program, and it passes every check" \
    sh -c "$RISCOS_HOST-gfortran -O2 -static -o '$OUT/fprog' '$OUT/f.f90' && '$HERE/check-all.sh' '$OUT/fprog'"
fi
if [ -f "$RISCOS_TOOLCHAIN/$RISCOS_HOST/lib/libgomp.a" ]; then
  printf '#include <omp.h>\nint main (void) { int n = 0;\n#pragma omp parallel reduction (+:n)\n  n++;\n  return n < 1; }\n' > "$OUT/omp.c"
  expect 0 "OpenMP (1.15-mwc3): -fopenmp links a static program, and it passes every check" \
    sh -c "$CC -mfpu=vfpv3 -fstack-clash-protection -fopenmp -static -o '$OUT/omp' '$OUT/omp.c' && '$HERE/check-all.sh' '$OUT/omp'"
fi
no_weak_pthreads() {  # fails, naming them, if a toolchain library refers to UnixLib's pthreads weakly
  local l w bad=0
  for l in "$RISCOS_TOOLCHAIN/$RISCOS_HOST"/lib/*.a "$RISCOS_TOOLCHAIN"/lib/gcc/$RISCOS_HOST/*/*.a; do
    [ "$(basename "$l")" = libunixlib.a ] && continue
    w=$($RISCOS_HOST-nm "$l" 2>/dev/null | awk '$1 == "w" && $2 ~ /^pthread_/ && $2 !~ /_np$/ {print $2}' | sort -u | tr '\n' ' ')
    [ -n "$w" ] && { echo "$(basename "$l"): $w"; bad=1; }
  done
  return $bad
}
expect 0 "toolchain (1.15-mwc3): no library refers to UnixLib's pthreads weakly (a static link would leave them null)" \
  no_weak_pthreads
expect 0 "toolchain (1.15-mwc4): std::random_device reads /dev/urandom (it isn't a fixed mt19937)" \
  sh -c "strings '$RISCOS_TOOLCHAIN/$RISCOS_HOST/lib/libstdc++.a' | grep -qx /dev/urandom"
[ $fails = 0 ] && echo "checks selftest passed"
exit $fails
