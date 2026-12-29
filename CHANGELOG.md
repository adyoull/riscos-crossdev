# Changes

## 1.22

- **A new toolchain, 1.22, with UnixLib 5.0.3.21** (was 5.0.3.19), from
  riscos-unixlib: see its
  [release notes](https://github.com/adyoull/riscos-unixlib/releases/tag/v5.0.3.21).
  Rebuild to pick it up; everything links unchanged.
- **The optional GCC 16 toolchain, 1.22,** is rebuilt against UnixLib 5.0.3.21.

## 1.21

- **A new toolchain, 1.21, with UnixLib 5.0.3.19** (was 5.0.3.18), from
  riscos-unixlib: see its
  [release notes](https://github.com/adyoull/riscos-unixlib/releases/tag/v5.0.3.19).
  Rebuild to pick it up; everything links unchanged.
- **The optional GCC 16 toolchain, 1.21,** is rebuilt against UnixLib 5.0.3.19.

## 1.20

- **A new toolchain, 1.20, with UnixLib 5.0.3.18** (was 5.0.3.17), from
  riscos-unixlib: see its
  [release notes](https://github.com/adyoull/riscos-unixlib/releases/tag/v5.0.3.18).
  Rebuild to pick it up; everything links unchanged. Use it in place of
  1.19 if your program uses other cores (MWC).
  - **A fault in a thread on another core is always reported.** About
    once in 2,000 it wasn't, and a program waiting for that thread then
    stopped the desktop.
  - A signal handler that waits for a lock it can't get: the message now
    says which lock, and who asked for it.
- **The optional GCC 16 toolchain, 1.20,** is rebuilt against UnixLib 5.0.3.18.
- **Releases are built on GitHub** (docs/CI.md): when riscos-unixlib has a
  new release, `toolchain-release.yml` builds both toolchains, checks them,
  and opens a pull request with a draft release; merging it publishes the
  release. 1.20 itself was built by hand.

## 1.19

- **A new toolchain, 1.19, with UnixLib 5.0.3.17** (was 5.0.3.16), from
  riscos-unixlib. Rebuild to pick it up; everything links unchanged.
  - **`pthread_join` could wait for ever** if called just as the other
    thread ended (found and fixed by David Sharp).
  - **A mutex or read-write lock left as all zeros works,** as on Linux.
    A lock that used to be ignored is now really taken: a program that
    never unlocks one can now wait for ever, as on Linux.
  - A signal handler can unlock a mutex another thread waits for.
  - Two programs faulting at almost the same moment no longer get each
    other's registers.
  - **Threads on other cores (MWC):** `poll` and `select` keep time and
    wake at once on a write; `sigsuspend` no longer misses a signal that
    came just before; the desktop no longer stops while such a thread
    reads a file without a pause.
  - The details are in riscos-unixlib's CHANGELOG.
- **The optional GCC 16 toolchain, 1.19,** is rebuilt against UnixLib
  5.0.3.17.

## 1.18

- **A new toolchain, 1.18, with UnixLib 5.0.3.16.** It replaces 1.17.
  **Move from 1.17 to 1.18:** 1.17's UnixLib 5.0.3.15 could lose a
  thread's registers when it carried on after a SIGSEGV or SIGILL handler
  while other threads ran (JITs and garbage collectors, such as
  OpenJDK's). 5.0.3.16 fixes that, and a tick at the error handler's
  entry that could let another thread's fault replace the report. Rebuild
  to pick it up; everything links unchanged. Everything listed under 1.17
  below is in 1.18.
- **The optional GCC 16 toolchain, 1.18,** is rebuilt against UnixLib
  5.0.3.16.

## 1.17 (replaced by 1.18)

- **A new toolchain, 1.17, with UnixLib 5.0.3.15** (was 5.0.3.14), from
  riscos-unixlib. Rebuild to pick it up; everything links unchanged.
  - **Threads on one core:** a thread busy inside UnixLib can no longer
    keep the others waiting for up to a second; `sleep` in a Wimp task
    lets the core idle.
  - **Threads on other cores (MWC):** thread priorities (`SCHED_FIFO`,
    `SCHED_RR`, nice) with MWC 1.17 or later; a thread no longer sleeps
    holding UnixLib's lock; fewer SWIs sent to core 0.
  - **Maths and formatting:** `lrint (0.5)` is 0, `rint` is right from
    262144 to 524288, `asprintf` with `%lld` before `%s` no longer
    crashes, `strtod` and printf's floats are thread-safe.
  - **Memory:** `aligned_alloc`; `qsort_r` declared; large mallocs are
    zeroed (`UnixLib$MallocZero 0` turns that off).
  - **Files:** `poll` follows POSIX; a failed open for writing no longer
    leaves an empty directory.
  - Faster semaphores, recursive mutexes and console output.
  - The details are in riscos-unixlib's CHANGELOG.
- **The optional GCC 16 toolchain, 1.17,** is rebuilt against UnixLib
  5.0.3.15.

## 1.16

- **A new toolchain, 1.16, with UnixLib 5.0.3.14** (was 5.0.3.13), from
  riscos-unixlib. Rebuild to pick it up; everything links unchanged.
  - **Threads on other cores (MWC):** `pthread_join` after
    `Wimp_CloseDown` returns; a Wimp task closing down while such a thread
    held UnixLib's lock no longer stops the desktop; `getenv` of a `$`
    variable from two threads at once no longer corrupts the heap; file
    reads there take one SWI to core 0, not four.
  - **Threads in general:** key destructors at thread exit follow POSIX;
    a main thread's `pthread_exit` no longer crashes at exit.
  - **Faults:** a fatal SIGSEGV/SIGBUS report names the data address.
  - `fegetexceptflag` and `feupdateenv`; `/dev/dsp` refuses what it
    can't do with ENODEV; anonymous `mmap` of 2 GB or more fails at once.
  - The details are in riscos-unixlib's CHANGELOG.
- **Mixed programs:**
  - `dlopen ("libc.so")` (and `libm`, `libpthread`, `libdl`, `librt`,
    `libutil`, with or without a version) gives the program's handle, as
    `dlopen (NULL)` does: UnixLib is part of the program. JNA's
    `Native.load ("c", …)` works. From the OpenJDK port.
  - A library that needs a name nothing loaded has now says so without
    blaming the program alone: a library may be from another release (use
    a matching set) or newer than the program. Found by riscos-mesa and
    Octave.
- **The optional GCC 16 toolchain, 1.16,** is rebuilt against UnixLib
  5.0.3.14.

## 1.15

- **A new toolchain, 1.15, with UnixLib 5.0.3.13** (was 5.0.3.12), from
  riscos-unixlib. Rebuild to pick it up; everything links unchanged.
  - **Threads on the Pi's other cores**, with the Multicore module (MWC),
    for programs that ask (`pthread_attr_setmwc_np`,
    `pthread_mwc_default_np` or `UnixLib$MWC=1`). Without MWC, or
    without asking, threads run on core 0 as before.
  - **Faster:** per-thread malloc caches on every core, malloc that
    doesn't slow down as the heap fragments, quicker stdio, mutexes that
    don't take the library lock when free, clocks with fewer SWIs.
  - **Memory:** anonymous `mmap` uses the program's own areas (removed at
    exit); large blocks get areas of their own; opt-in thread stacks with
    guard pages; `mallinfo`, `malloc_stats`, `mallopt`.
  - **New functions:** the `*at` functions, `pread`/`pwrite`,
    `statvfs`, `fdopendir`, `posix_spawn`, `getifaddrs`, `getauxval`,
    `getrandom`/`getentropy`, `<sys/sysinfo.h>`, `<stdio_ext.h>`,
    `__stack_size` for the main stack, and more.
  - **Fixes:** microsecond `gettimeofday`, `getrusage` and CPU time;
    `clock ()` from the program's start; Unix names like `c` and `h`;
    redirected output after `popen`; `sysconf` no longer `const`.
  - The details are in riscos-unixlib's CHANGELOG.
- **Fortran:** `arm-riscos-gnueabihf-gfortran` and `libgfortran`, built
  on UnixLib like libstdc++. RISC OS can't delete an open file, so
  libgfortran closes it first (`CLOSE (STATUS='DELETE')`, scratch files).
- **OpenMP:** libgomp, so `-fopenmp` works. Its threads use MWC's worker
  cores when MWC is loaded (`GOMP_MWC=0` keeps them on core 0).
- **`std::random_device` reads `/dev/urandom`** (UnixLib's, from the
  CryptRandom module); it was a fixed mt19937, the same numbers in every
  program. Recompile, not just relink, code that constructs one.
- **GCC's thread layer refers to UnixLib's pthreads strongly:** a weak
  reference stays null in a static link (GCC 16's libgfortran crashed).
- **Mixed programs:**
  - shared libraries' global constructors and destructors run
    (`RISCOS_SO_LDFLAGS` has `-Wl,-Bsymbolic-functions`, and
    `check-shared-lib.sh` reports a library whose wouldn't);
  - `-ldl` looks names up in the program and its libraries
    (`dlopen (NULL)`, `RTLD_DEFAULT`, `RTLD_NEXT`, `dladdr`, and `dlopen`
    of a loaded library, by name or path);
  - stand-ins for `libgfortran.so.5` and `libgomp.so.1`.
- **The toolchain tarballs have no `.la` files** (they named the build
  directory).
- **The optional GCC 16 toolchain, 1.15,** has the same: rebuilt against
  UnixLib 5.0.3.13, with Fortran and OpenMP.
- Found and asked for by the Octave, SolveSpace, OpenJDK and Multicore
  ports, which tested the 1.15-mwc toolchains below on a Pi 4.

## 1.15-mwc (test toolchains for the MWC work; not releases)

On the `mwc` branch: toolchains with UnixLib 5.0.3.13 release candidates,
for the ports testing Multicore (MWC). 1.15, above, is the release that
followed UnixLib 5.0.3.13.

- **1.15-mwc4: UnixLib 5.0.3.13-rc53**, plus a real `std::random_device`:
  - **UnixLib rc53** (rc43–rc53): among others, a malloc cache for core 0,
    `clock ()` and `getrusage` fixed (process time to the microsecond),
    the `*at` functions, `getrandom`/`getentropy`, `<sys/sysinfo.h>`,
    `<stdio_ext.h>`, a main stack sized by `__stack_size`, and Unix
    directories named `c`, `h` and so on. Details in riscos-unixlib's CHANGELOG.
  - **`std::random_device` reads `/dev/urandom`** (UnixLib's, from the
    CryptRandom module). GCC 10's libstdc++ checks for `/dev/urandom` only
    when it isn't cross-compiled, so its `random_device` was a fixed
    mt19937 and every program got the same "random" numbers
    (`toolchain/random-device-gcc10.2.0.patch` says yes for RISC OS). GCC
    16's already read `/dev/urandom`, and now also has `getentropy`
    (CryptRandom directly). A selftest checks it. Found by the Octave port.
    **Recompile, don't just relink,** any file that constructs a
    `std::random_device` with GCC 10: its constructor is inline, and code
    compiled with 1.15-mwc3's headers still asks for the fixed mt19937
    (`nm file.o | grep random_device` shows `_M_init_pretr1`; rebuilt, it
    shows `_M_init`). Found by the Octave port, which confirmed the fix on
    the Pi.
  - The `dlsym` and `.la` changes below are in it.
- **Also in 1.15-mwc4** (committed after 1.15-mwc3; with an older toolchain,
  `toolchain/libdl/install.sh` installs the new `libdl.a`):
  - **`dlsym` works in mixed programs:** `-ldl` looks names up in the
    program and the libraries ld-riscos loaded (`dlopen (NULL)`,
    `RTLD_DEFAULT`, `RTLD_NEXT`, `dladdr`, and `dlopen` of a library that is
    already loaded). Static programs are as before. Asked for by the Octave
    port. After the tag: `dlopen` by a path (`/App/lib/libjvm.so`) matches a
    library's SONAME against the path's last part, and a library loaded
    through `LD_LIBRARY_PATH` (`JavaSrv:libjvm/so`) by its RISC OS name
    (the OpenJDK port's fix, tested on the Pi).
  - **The toolchain tarball has no `.la` files** (as the GCC 16 tarball
    already hadn't): they named the build directory, and a
    toolchain unpacked by hand failed every libtool link of C++ or Fortran.
    `make prebuilt` already pointed them at the right place (and
    `relocate.sh` now has nothing to do for a toolchain without them); with
    the 1.15-mwc3 tarball unpacked by hand, run `toolchain/relocate.sh DIR`
    or delete them. Found by the Octave port (and riscos-mesa, for 1.8.1).
- **1.15-mwc3: UnixLib 5.0.3.13-rc42**, plus Fortran and OpenMP:
  - **UnixLib rc42:** malloc caches for threads on worker cores (rc25–rc31:
    CuraEngine on 4 threads 7.26 s → 4.50 s), its own mmap page cache, and
    `sysconf` no longer declared `const` (rc42: a program that opted in to
    MWC could still be told 1 core).
  - **gfortran:** `arm-riscos-gnueabihf-gfortran` and a static
    `libgfortran.a`, in both toolchains, built against UnixLib like
    libstdc++ (stack probes, VFPv3, no old `errno`). Asked for by the
    Octave port. RISC OS can't delete an open file, so libgfortran closes a
    file before deleting it (`CLOSE (STATUS='DELETE')`, scratch files).
  - **OpenMP:** libgomp in both toolchains, so `-fopenmp` works out of the
    box. Its team's threads run on MWC's worker cores, and it counts them
    (`MWC_Info`); `GOMP_MWC=0` keeps them on core 0. The SolveSpace port's
    patch and tests (`toolchain/libgomp-riscos-mwc-gcc10.2.0.patch`).
  - **GCC's thread layer refers to UnixLib's pthreads strongly** (both
    compilers). GCC's C runtime libraries referred to `pthread_*`
    weakly, and in a static link a weak reference doesn't pull a function
    out of `libunixlib.a`. GCC 16's libgfortran called a null
    `pthread_rwlock_wrlock`, so a `WRITE` to a character variable crashed
    or quietly ended the program on the Pi. UnixLib always has every
    pthread function (as glibc 2.34 and later do), so `GTHREAD_USE_WEAK`
    is 0 on RISC OS, as libstdc++ already had it. A selftest checks that no
    toolchain library refers to them weakly.
  - **Shared libraries' global constructors and destructors run:**
    `RISCOS_SO_LDFLAGS` has `-Wl,-Bsymbolic-functions`, and
    `checks/check-shared-lib.sh` reports a library whose constructors
    RISC OS's loader wouldn't run (found by the Octave port).
  - **Mixed programs:** stand-ins for `libgfortran.so.5` and `libgomp.so.1`.
  - **GCC 16's GCC and target libraries rebuilt** against rc42's headers
    (binutils kept from mwc2). Its source is gcc-mirror's
    `releases/gcc-16.2.0` tag (`git archive`), as ftp.gnu.org couldn't be
    reached from the build machine; BUILDINFO.txt lists it.
- **1.15-mwc2: UnixLib 5.0.3.13-rc19** (a thread on another core can grow
  the heap).
  - **The GCC 16 toolchain's own libraries are rebuilt** against the new
    UnixLib headers. In mwc1, `libstdc++.a`, `libstdc++exp.a` and
    `libstdc++fs.a` were 1.13's and still read the global `errno`
    (found by Strada).
  - **`checks/check-old-errno.sh`:** names libraries and objects that
    refer to the global `errno`, i.e. were built with UnixLib headers from
    before 5.0.3.13-rc4. On an MWC worker such code reads core 0's errno.
    `make check` runs it over every library in the toolchain.
  - **Mixed programs export `__errno_location`:** `RISCOS_MIXED_LDFLAGS`
    adds `-Wl,-u,__errno_location` when the toolchain's UnixLib has it,
    so shared libraries (riscos-mesa's) can find it whatever the
    program's own code uses (asked by riscos-mesa).
- **1.15-mwc1: UnixLib 5.0.3.13-rc18.**

## 1.14

- **A new toolchain, 1.14, with UnixLib 5.0.3.12** (was 5.0.3.10), from
  riscos-unixlib: 5.0.3.11's fixes and speed-ups, and 5.0.3.12's word-aligned
  data. Rebuild to pick it up; everything links unchanged.
  - **`__thread` and C++ `thread_local` are one per thread.** In a static
    program that made threads, they were shared by every thread unless it
    happened to call `pthread_cancel`. Check threaded ports that set one
    in one thread and read it in another.
  - **`memcpy` and `setjmp` no longer die on a fresh stack page**
    ("ARMEABISupport could not handle an abort").
  - Thread fixes: a thread exiting with thread-specific values no longer
    races `malloc`; `pthread_suspend_thread`, `pthread_rwlock_init`,
    `pthread_once` and timed condition waits fixed. `socketpair` can't
    hang, `bcopy` copies the right way, `scanf` takes `ll`, `hh`, `j`,
    `z` and `t`, `fread`/`fwrite` take very large counts, `.fini_array`
    runs at exit, and `mkdtemp` is new.
  - **`sysconf(_SC_NPROCESSORS_ONLN)` is 1** (or `UnixLib$Processors`)
    for code built with the new headers; it was 2048. Set
    `UnixLib$Processors` in `!Run` if a port wants more worker threads.
  - **Faster** on a Pi 4: `strstr` about 8 times, `memcmp` and
    `strcasecmp` 4 times, `strcmp`, `strncpy`, `strrchr` 2 to 3 times,
    `pthread_getspecific` (and `thread_local`) 15 times; base-10
    `strtol`/`atoi` twice.
  - **UnixLib aligns its own data now** (5.0.3.12), so the toolchain build
    no longer adds the `.balign 4` that 1.13 did. The check after the build
    stays, and the library is the same either way.
- **The optional GCC 16 toolchain, 1.14,** links the same UnixLib 5.0.3.12.
  The compiler is unchanged from 1.13.

## 1.13

- **Programs no longer risk aborting at start-up on a Pi.** UnixLib's
  assembler gave some of its word data (and crt0's) no alignment, so
  where the linker put it depended on the program. In some programs a
  word ended up at an odd address, and UnixLib's own start-up aborted
  ("abort on data transfer") on RISC OS 5 with alignment exceptions on,
  the normal setting on a Pi. RISC OS on Linux doesn't check, so it never
  showed there. Reported by Geofrey Baxendale on the ROOL forum (Groove
  wouldn't start); found by the Groove port.
  - **Every program built with 1.12 or earlier could be affected**, by
    chance, depending on its link. Groove and YTDL are; others were lucky.
    **Rebuild with 1.13.**
  - The toolchain build adds `.balign 4` after every bare `.data` in
    UnixLib's assembler (13 places, `crt0.s` and `gcrt0.s` among them), and
    checks the result. Nothing else in UnixLib changes.
  - **`checks/check-data-align.py`:** a new check, run by `check-all.sh` on
    every program. It wants word data on word boundaries in a program, and
    word-aligned data sections in a library or object (`--fix` mends one).
    It's based on the Groove port's tools.
- **A new toolchain, 1.13, with UnixLib 5.0.3.10**, from riscos-unixlib.
- **An optional GCC 16.2.0 toolchain** (binutils 2.45.1), for ports that
  need a newer compiler (C++23: WebKitGTK 2.46 and later). **GCC 10.2 stays
  the default**; nothing changes for a port that doesn't choose it.
  [docs/GCC16.md](docs/GCC16.md).
  - It's a separate tarball (`riscos-crossdev-toolchain-gcc16-…`), used by
    pointing `RISCOS_TOOLCHAIN` at it, or built with
    `toolchain/gcc16/build.sh`.
  - It links the same UnixLib 5.0.3.10 as the default toolchain, built by
    GCC 10.2.
  - **Measured on a Raspberry Pi 4** against GCC 10.2, test programs shaped
    like WebKit's JavaScriptCore run as fast or faster with it. Three
    GCC 16 slowdowns are fixed (`toolchain/gcc16/README.md`): deep
    recursive inlining (recursive code 11% slower; now 6% faster),
    `std::to_string` copying a 201-byte table per call (2.4 times slower;
    now 1.4 times faster), and `std::unordered_map` scanning small tables
    (string lookups 17% slower; now level).
  - libatomic (`-latomic`) for atomics on objects larger than 8 bytes.
  - A fix for GCC 16's register allocation in Thumb-2
    (`toolchain/gcc16/crossdev-arm-callee-save-cost.patch`): without it,
    GCC 16 spilled values across calls to the stack instead of using r8-r11
    (2-3% on call-heavy code).
  - WebKit's JavaScriptCore runs Octane as fast as with GCC 10 on a Pi 4
    (RegExp 4.6% faster), measured by the web browser port.
  - The RISC OS patches to GCC, libstdc++ and binutils are Rob Heaton's,
    from riscos-gcc16. `toolchain/gcc16/crossdev-driver-specs.patch` gives
    it 1.12's driver: static by default, mixed programs, `-pthread`.
- `toolchain/fetch.sh` takes another source list (`SOURCES_FILE`).
- `checks/selftest.sh` asks the compiler where libgcc.a is.

## 1.12

- **A new toolchain, 1.12, with UnixLib 5.0.3.9** (was 5.0.3.7), from
  riscos-unixlib:
  - `lseek` past the end of a file no longer extends it (SQLite's "file
    is not a database" on new databases);
  - mmap with `PROT_NONE` or `PROT_READ` no longer aborts with
    ARMEABISupport 1.08;
  - `__pthread_vfp_reclaim()` in `<unixlib/local.h>`, for Thumb programs
    to call after Wimp_Poll;
  - no struct or argument changes: relink to pick them up.
- **Mixed programs link the whole of UnixLib** and export it, not only the
  parts in use, so a newer library pack can use any UnixLib function
  without the program being relinked. About 750 KB more per program;
  `examples/mixed`'s WimpSlot is now 2048K. `-no-whole-unixlib` turns it
  off for one program.
  - `check-shared-lib.sh` warns if a library exports its own copy of a
    UnixLib or libstdc++ function, which the program's would now replace.
    `!GTKLibs` 3.24.52-20 and `!MesaLibs` 20.3.5-19j have none.
- **`crtmixed.o` checks at start-up that every name a library needs is
  defined.** A library newer than the program (riscos-mesa's libEGL
  needing `strcspn`) made the program end silently when that code first
  ran; now it stops at once with an error box naming the library and the
  name.
- **`checks/check-pack-imports.sh`:** compares a new version of a library
  pack with saved lists for the old one, and says what it newly needs
  from programs (docs/MIXED.md, "Updating a library pack").

## 1.11.3

The toolchain is 1.11's. More of what ports found running mixed programs
(docs/MIXED.md):

- **Several library directories** in `LD_LIBRARY_PATH` are separated by
  `;` (`/MyProgLibs:;/GTKLibs:;/MesaLibs:`). Tested by riscos-mesa; `:`
  alone doesn't work.
- **`!Run` sets a `WimpSlot`** big enough for the program. A big mixed
  program started from the Filer without one stops with "Wimpslot not big
  enough to run ELF program" (riscos-mesa). `examples/mixed`'s `!Run` now
  sets one.
- **Shared libraries must be ARM code:** `-fPIC` can't be assembled as
  Thumb-2, so an application that must be Thumb-2 throughout can't be a
  shared library.

## 1.11.2

The toolchain is 1.11's. From riscos-mesa's shared builds of the devkit:

- **`RISCOS_SO_LDFLAGS` is `-shared -nodefaultlibs`** (was `-nostdlib`).
  `-nostdlib` also dropped the start files and `__dso_handle`, so a C++
  library with static objects didn't link. Tested on RISC OS on Linux:
  such a library's objects are built when it loads and destroyed, in
  order, at exit. `checks/selftest.sh` builds one.
- **docs/MIXED.md:** archives holding an object twice, `--gc-sections`, a
  shared SDL needing `-ldl`, stripping, and riscos-mesa's shared devkit
  libraries (test build 20.3.5-19c, `!MesaLibs`).

## 1.11.1

Documentation only; the toolchain is 1.11's.

- Every document brought up to 1.11 and mixed programs: USING.md (the
  link settings, AIF and the new example), RISCOS-RULES.md section 7,
  SETUP.md, TESTING.md (the new checks), PI-TESTING.md (what a mixed
  program needs; PThreadTicker 0.04), REFERENCE.md, AGENTS.md and the
  README (UnixLib 5.0.3.7; four examples).
- MIXED.md: the Pi result (mixed Geany and L3afpad alongside Iris, on
  RISC OS 5), and CMake under "Not done yet" (`riscos.cmake` links
  `-static`).

## 1.11

- **A new toolchain, 1.11, with UnixLib 5.0.3.7** (was 5.0.3.6), from
  riscos-unixlib, and PThreadTicker 0.04. UnixLib's changes: shared memory
  with ARMEABISupport 1.08 as well as 1.05, and starting mixed programs.
  Its code is the same as 5.0.3.7-rc4, which the test builds used.
- **Mixed programs** (docs/MIXED.md): UnixLib, libstdc++ and libgcc linked
  into the program, its other libraries shared through !SharedLibs
  (SOManager and `ld-riscos/so/2`). Programs that use the same library
  file share one copy. Static programs are built exactly as before.
  - Link with `-rdynamic` (`RISCOS_MIXED_LDFLAGS`); build libraries with
    `RISCOS_SO_CFLAGS`, `RISCOS_SO_LDFLAGS` and `RISCOS_SO_LIBS`, or from
    a static archive with `$(call RISCOS_SO_FROM_A,...)`.
  - The driver links `crtmixed.o` (C++ exceptions between a program and
    its libraries) and libstdc++ into a mixed program, even a C one, so
    C++ libraries work.
  - One UnixLib, always: `crtmixed.o` stops a program whose libraries
    loaded a real shared UnixLib; stand-ins (`$(RISCOS_MIXED_STUBS)`) and
    `riscos-mixed-exports` let libraries built for fully shared programs
    (GCCSDK's) use the program's UnixLib.
  - Checks: `check-static.sh` accepts a mixed program;
    `check-shared-lib.sh` checks its libraries; `check-mixed-package.sh`
    checks a package, with its library packs.
  - `examples/mixed` builds `!MixHello`.
  - Tested on RISC OS 5 on a Raspberry Pi with riscos-gtk's mixed Geany and
    L3afpad, sharing one copy of GTK's libraries; and on RISC OS on Linux
    with MixTest, and with static, mixed and fully shared programs running
    at once.
- **`-pthread` works**, as on Linux (`_REENTRANT`, `-lpthread`).
- **docker.yml** doesn't tag a test build or release candidate's image
  `:latest`.
- The test builds 1.11-test1 and 1.11-test2 led up to this release.

## 1.11-test2 (test build, branch `mixed-link-test`)

- **`-pthread` works** (the driver rejected it): as on Linux, it defines
  `_REENTRANT` and links `libpthread` (empty: UnixLib has the threads), so
  meson, CMake's `Threads` and configure scripts that pass it work. The
  toolchain is rebuilt for it; otherwise it's 1.11-test1's (UnixLib
  5.0.3.7-rc4, PThreadTicker 0.04). Threaded programs still ship the
  PThreadTicker module, static or mixed.
- **One UnixLib in a mixed program, always** (docs/MIXED.md):
  - `crtmixed.o` stops the program before `main` if a library loaded a
    real shared UnixLib, libstdc++ or libgcc_s;
  - the new `checks/check-mixed-package.sh PROGRAM LIBDIR` checks an app's
    libraries, and every name they need; `examples/mixed` runs it.
- **Libraries built for fully shared programs** (GCCSDK's) work in a mixed
  program, with its own UnixLib:
  - empty stand-ins for `libunixlib.so.5`, `libstdc++.so.6`,
    `libgcc_s.so.1` and `libm.so.1` (`lib/mixed-stubs`,
    `$(RISCOS_MIXED_STUBS)`) go in the app's lib directory;
  - `riscos-mixed-exports LIBS` gives the link options that export what
    C++ libraries need (their names are versioned);
  - `check-shared-lib.sh --stand-ins` accepts such libraries.
- `RISCOS_MIXED_LDFLAGS` adds `-Wl,-rpath-link` to the stand-ins.
- Tested on RISC OS on Linux: a static, a mixed, a fully shared and a
  mixed C++ program running at once.

## 1.11-test1 (test build, branch `mixed-link-test`)

- **Mixed programs** (docs/MIXED.md): UnixLib, libstdc++ and libgcc linked
  into the program, its other libraries shared through !SharedLibs.
  - `-rdynamic` leaves a link dynamic (every other link still gets
    `-static`).
  - `crtmixed.o` (`toolchain/mixed/`) is linked into such programs, so
    that C++ exceptions pass between a program and a library.
  - `riscos.mk` has `RISCOS_MIXED_LDFLAGS`, `RISCOS_SO_CFLAGS`,
    `RISCOS_SO_LDFLAGS` and `RISCOS_SO_LIBS`.
  - `checks/check-static.sh` accepts a mixed program, and the new
    `checks/check-shared-lib.sh` checks its libraries.
  - `examples/mixed` builds `!MixHello`.
- **The toolchain is rebuilt with UnixLib 5.0.3.7-rc4**, which starts a
  mixed program correctly (its J1 change), with PThreadTicker 0.04.
- **docker.yml** doesn't tag a test build or release candidate's image
  `:latest`.

## 1.10

- **A new toolchain, 1.10, with UnixLib 5.0.3.6** (was 5.0.3.5), from
  riscos-unixlib. Semaphores work:
  - `sem_timedwait` exists (it failed with ENOSYS) and is declared in
    `<semaphore.h>`;
  - `sem_wait` blocks, rather than polling and leaking memory;
  - `sem_post` is safe in a signal handler.
  Only `sem.o`, `<semaphore.h>` and the generated `<unixlib/stubs.h>`
  change. Configure scripts (SDL's among them) now find `sem_timedwait`, so
  reconfigure libraries built with 1.9 or earlier that use semaphores.
  `make check` checks that `sem_timedwait` is declared and links.
  PThreadTicker is still 0.03. The tarball is
  `riscos-crossdev-toolchain-1.10-x86_64-linux.tar.xz`, attached to the
  v1.10 release; everything else is as in 1.9.
- The ports' latest fakes (pull request #9).

## 1.9

- **A new toolchain, 1.9, with UnixLib 5.0.3.5** (was 5.0.3.3), from
  riscos-unixlib. Its changes since 5.0.3.3:
  - threads and signals work on RISC OS for Linux;
  - sub-second interval timers repeat;
  - `getgrgid_r` and the other group and password lookups follow POSIX;
  - file names starting with several slashes (`///RAM::...`, from
    `file:///` URIs) work;
  - `pthread_attr_setscope` and the other scheduling attributes exist;
  - `strnlen`, `strndup`, `stpcpy` and `stpncpy` are declared without
    `_GNU_SOURCE`;
  - `rename()` works on a file whose type isn't the one its extension
    gives.
  No struct, argument or header changes beyond those declarations: relink
  to pick them up. PThreadTicker is still 0.03. The tarball is
  `riscos-crossdev-toolchain-1.9-x86_64-linux.tar.xz`, attached to the v1.9
  release; GCC, binutils and the rest are as in 1.4. It has the libdl stub
  installed.
- **`.github/workflows/docker.yml` waits for the toolchain tarball** when a
  release brings its own, since the tag is pushed before the tarball is
  uploaded.
- `docs/SETUP.md`: building the toolchain from source needs meson
  (Debian's QEMU source has no bundled copy).

## 1.8.3

- **The riscos-mesa devkit 20.3.5-17** (was 20.3.5-16), from the daily
  dependency update (pull request #6). Ports that pin 17 now use the
  image's devkit instead of downloading it.
- **`-ldl` links:** `make prebuilt` and `make toolchain` install `libdl.a`,
  a stub (`toolchain/libdl/`). `dlopen` and `dlsym` fail and `dlerror`
  says why: RISC OS programs are static, so nothing can be loaded at run
  time. Builds that link `-ldl` (CMake's `CMAKE_DL_LIBS`, many configure
  scripts) failed with "cannot find -ldl". From riscos-openttd. **With a
  toolchain installed by 1.8.2 or earlier, run `toolchain/libdl/install.sh`
  once.**
- **The image has more of what several ports share:** python3-pil (riscos-gtk,
  fheroes2, YSFlight), libsdl2-dev (Julius, VCMI) and g++-13-multilib
  (32-bit C++ tests against the Fake RISC OS). Ports listing them in
  `PACKAGES` can drop them.
- **Fixed: 32-bit builds that include `<errno.h>` failed** ("asm/errno.h:
  No such file"): gcc-13-multilib, unlike gcc-multilib, doesn't link
  `/usr/include/asm`. `fake/fake.mk` now finds it in the 64-bit headers,
  the image has the link, and `docs/SETUP.md` gives it for your own
  machine. The Fake RISC OS's self-test includes `<errno.h>`, so
  `make check` checks it.
- `docs/CI.md`: ThreadSanitizer can't run in the image on GitHub's runners
  (from riscos-vcmi).
- The ports' latest fakes (pull requests #4, #7 and #8).
- Nothing else changes: the toolchain tarball is 1.4's.

## 1.8.2

- **The container image has what several ports' builds share:** meson,
  python3-packaging and python3-mako (GLib, GTK and Mesa are meson builds;
  FFmpeg's dav1d too), and g++-arm-linux-gnueabihf (C++ code built for ARM
  Linux, to test under QEMU). riscos-gtk and riscos-mesa asked for them.
  `docs/SETUP.md` lists them as optional.
- **`PACKAGES` in `ci/riscos-build.yml` and `ci/riscos-deps-update.yml`:**
  Ubuntu packages one port needs that the image hasn't, installed before
  its build (riscos-gtk: `python3-pil shared-mime-info`). The image keeps
  what the kit uses or several ports share; `docs/CI.md` says so.
- **Fixed: the prebuilt toolchain's `.la` files named the directory it was
  built in** (`/opt/b14/toolchain/env`). A libtool link of C++ code then
  failed: libtool follows `libstdc++.la` to `libm.la` and `libunixlib.la`
  by that path. `make prebuilt` now runs the new `toolchain/relocate.sh`,
  which points them at where the toolchain is. **With a toolchain from 1.8.1
  or earlier, run `toolchain/relocate.sh` once** (or `make prebuilt` into
  an empty directory). `make check` checks it. Found by riscos-mesa.
- **`checks/check-fpu.sh` refuses a stripped program** (exit 2), instead of
  reporting VFPv4 instructions that aren't there: without its mapping
  symbols, objdump decodes the literal pools as code. Check the unstripped
  ELF. Found by riscos-mesa.
- **`checks/check-unixlib.sh` no longer needs gawk:** it works with mawk.
  Found by riscos-mesa and riscos-softmidi.
- Nothing else changes: the toolchain tarball is 1.4's, the devkit 20.3.5-16.

## 1.8.1

- **The container image has the packages for building from source:** those
  `docs/SETUP.md` lists for `make toolchain` (autoconf 2.69 and 2.64,
  automake 1.11, libtool, texinfo, gperf, flex, bison, m4, ninja and
  GLib's headers). GCCSDK's builds regenerate their configure scripts with
  autoconf 2.69 and automake 1.11; riscos-unixlib's library build needs
  them, and asked for them.
- The ports' latest fakes (the weekly update's pull request #3).
- Nothing else changes: the toolchain is 1.4's, the devkit 20.3.5-16.

## 1.8

- **A container image of each release,** `ghcr.io/adyoull/riscos-crossdev:<version>`:
  Ubuntu 24.04 with every package `make check` needs, the release's
  toolchain and devkit installed, and `RCD_DIR`, `RISCOS_TOOLCHAIN` and
  `RISCOS_DEVKIT` set. `docker run --rm -v "$PWD":/src <image> make` builds
  a project on any machine with Docker. `docker/Dockerfile`.
- **`.github/workflows/docker.yml`** builds the image for each release tag,
  runs `make check` inside it, builds `examples/wimp` from outside the kit,
  and only then publishes it.
- **Workflows for your port's repository, in `ci/`:** `riscos-build.yml`
  builds it in the image on every push and pull request;
  `riscos-deps-update.yml` checks daily whether anything named in its
  `.riscos-deps` (riscos-crossdev, riscos-mesa, riscos-ffmpeg, ...) has a
  newer release, builds with it, and opens a pull request saying whether
  that worked. It never merges or releases anything. `docs/CI.md` says how
  to use them, and how the repositories feed each other.
- **riscos-crossdev updates its own upstreams the same way:** `.riscos-deps`
  names riscos-mesa and riscos-unixlib; `.github/workflows/update-deps.yml`
  opens a pull request, built and checked, when either has a newer release
  (`toolchain/deps-hook.sh` updates `devkit/DEVKIT` or `toolchain/SOURCES`).
  `toolchain/build.sh` now takes UnixLib's file names from `SOURCES`.
- **The riscos-mesa devkit 20.3.5-16** (was 20.3.5-15). The ports' latest
  fakes need it: riscos-ffmpeg's fake uses its `EGL_WINDOW_SCALE_RISCOS`.
  The two fakes updates opened by the weekly workflow are merged.
- **Fixed: `cmake/RiscOS.cmake` is now `cmake/RiscOSBuild.cmake`**
  (`include(RiscOSBuild)`). Its name differed from `cmake/riscos.cmake`
  only in case, so on macOS and Windows, which ignore case, a clone of 1.7
  to 1.7.2 had one file in place of the other. `make check` now fails on
  any two names that differ only in case.
- The toolchain is unchanged (1.4's tarball).

## 1.7.2

- **`AGENTS.md`:** a page for AI coding assistants working in this repo or
  porting a program with it: setup, the rules that matter (keep
  `RISCOS_CFLAGS`, run the checks on every link, what the QEMU exit
  statuses mean), what never to edit (`fake/ports/`, generated files), and
  how a release is made.
- Nothing else changes: the toolchain is 1.4's, the devkit 20.3.5-15.

## 1.7.1

- **The weekly fakes update works.** Its first run stopped installing
  packages: on Ubuntu 24.04 `gcc-multilib` and `gcc-arm-linux-gnueabihf`
  can't be installed together (apt exit 100). It now installs
  `gcc-13-multilib`, which gives `-m32` without the conflict, and uses the
  Node 24 versions of its actions (checkout v6, cache v5,
  create-pull-request v8).
- **SETUP.md** had the same package list: it now says `gcc-13-multilib`.
- Nothing else changes: the toolchain is 1.4's, the devkit 20.3.5-15.

## 1.7

- **Documentation for using the kit:** `docs/USING.md`, the guide from an
  empty directory to a zip for the Pi (Make, CMake, configure, libraries,
  C++, the app, testing, moving to a new release, a porting checklist), and
  `docs/REFERENCE.md`, every command, setting and file.
- **Two more examples,** built and tested by `make check`:
  `examples/wimp`, a desktop program (icon bar icon, window, menu) whose
  test fakes the ten Wimp SWIs it uses; and `examples/cmake`, one
  `CMakeLists.txt` built for RISC OS, for ARM Linux with ctest under
  `qemu-arm-aligntrap`, and for the host. `make examples` builds all three.
- **CMake:** `cmake/riscos.cmake` (toolchain file: static, the RISC OS
  flags, searches the toolchain and devkit, `pkg_check_modules` reads the
  devkit's `.pc` files), `cmake/RiscOS.cmake` (`riscos_checks()`,
  `riscos_aif()`), and `cmake/linux-arm-aligntrap.cmake`.
- **`package/png2sprite.py`:** sprite files (`!Sprites`) from PNGs, with a
  self-test. `riscos.mk` has `PNG2SPRITE` and `RISCOS_PKG_CONFIG`.
- **The ports' fakes stay current by themselves.** Where each came from is
  now `fake/fake_origin.md` (it replaces `fake/ports/MANIFEST`), with links
  to each file at its commit. `.github/workflows/update-fakes.yml` runs
  `fake/ports/update.sh` and `make check` every Monday and opens a pull
  request when a port's fakes change.
- **One set of SWI numbers:** `fake/swinames.h` is generated from UnixLib's
  `swis.h` and every port's `swis.h`, so a SWI a port adds reaches it
  automatically. `fake_origin.md` lists which SWIs each port defines.
- **The ports' headers are checked:** `fake/ports/check-headers.sh` (in
  `make check`) compares each port's `swis.h` and `kernel.h` with UnixLib's
  (SWI numbers, register masks, `_kernel_oserror`, `_kernel_swi_regs`).
  The ports keep their own headers.
- GitHub Issues are on: report problems there (README, Support).
- The toolchain is unchanged (1.4's tarball), and the devkit is still
  20.3.5-15.

## 1.6

- **Every port's fakes, in `fake/ports/`**: riscos-unixlib, riscos-mesa,
  riscos-gtk, riscos-ffmpeg, riscos-midisynth, riscos-matinee,
  riscos-reelhwaccel and riscos-ysflight, copied unchanged with where each
  came from (`MANIFEST`: repository, commit, path, sha256).
  `fake/ports/update.sh` takes the latest from GitHub and lists what
  changed. `make check` fails if a copy here is edited, and compiles the
  ones that stand on their own. `fake/ports/README.md` says what each fakes.
- The Fake RISC OS's `swis.h` now has every SWI number in UnixLib's
  `swis.h` (`fake/swinames.h`, from `fake/gen-swinames.sh`), and UnixLib's
  register masks: `_OUT(_FLAGS)` and `_RETURN(_FLAGS)` were wrong before
  (`_FLAGS` was the mask bit itself), and `_swix` returns
  `_kernel_oserror *`, as on RISC OS. `fake/selftest.c` tests the fake.
- `examples/hello` relinks when the toolchain changes (a stale `out/hello`
  linked with an older UnixLib went unnoticed until `check-unixlib.sh`).
- The toolchain is unchanged (1.4's tarball).

## 1.5

- The riscos-mesa devkit 20.3.5-15 (was 20.3.5-12). `make check-devkit`
  builds its six examples with the toolchain and runs every check on them.
- The toolchain is unchanged: UnixLib 5.0.3.3 is still riscos-unixlib's
  latest release, so `toolchain/PREBUILT` still names 1.4's tarball.

## 1.4

- Toolchain: UnixLib 5.0.3.3 (was 5.0.3.2), with riscos-unixlib's
  2026-10-04 audit fixes:
  - a wait for another thread inside `read()`/`write()` or stdio no longer
    stops a threaded program (a blocking `/dev/dsp` write through `fwrite`
    did);
  - `fork()` in a threaded EABI program;
  - the services database (`getservent`, `getservbyname_r`...);
  - `swprintf`/`wcsftime` with `%ls`/`%lc`;
  - exit codes 128-255;
  - a small gap after the heap no longer caps later heap areas.

  No ABI change (PThreadTicker 0.03, a 640-byte pthread RMA block): relink
  to get the fixes. New toolchain tarball.
- The riscos-mesa devkit 20.3.5-12. It's on GitHub, so `make devkit`
  downloads it.

## 1.3

- Toolchain: UnixLib 5.0.3.2 (was 5.0.3.1): `LLONG_MIN` is a `long long`,
  `getservbyname_r`, `getservbyport_r` and `getservent_r` exist, and
  eventfd works with threads. No ABI change (PThreadTicker 0.03, a 640-byte
  pthread RMA block); relink to get the fixes. New toolchain tarball.
- **Static only.** The toolchain has no shared target libraries
  (`libunixlib.so`, `libstdc++.so`, `libm.so`, `libgcc_s.so` are gone), and
  the compiler links statically even without `-static` (not with `-shared`,
  `-r` or `-mmodule`). Up to 1.2 a link without `-static` silently used
  `libunixlib.so`, so a newer `libunixlib.a` changed nothing for it, and
  libtool followed `libm.la` to `libm.so` even with `-static` (found by
  riscos-gtk).
- `checks/check-static.sh`, now part of `check-all.sh`: fails on a
  dynamically linked program. The checks self-test covers it.
- The riscos-mesa devkit 20.3.5-11 (UnixLib 5.0.3.1 programs, PThreadTicker
  0.03 in its `riscos/` folder).

## 1.2

- Toolchain: UnixLib 5.0.3.1 (was 5.0.2): a heap past 128 MB, `fork()` in
  EABI programs, `_exit(n)`, threads that run in Wimp programs polling more
  often than every 2 cs, and 5.0.3's SWI wrapper fixes. Everything must be
  relinked: the pthread RMA block is now 640 bytes, and
  `checks/check-unixlib.sh` now expects that (`TICKER_BLOCK=472` checks a
  program linked with 5.0.1 to 5.0.3). New toolchain tarball.
- The toolchain carries the PThreadTicker module (0.03) that UnixLib
  5.0.3.1 uses, in `riscos/` with its ReadMe and Licence. The build checks
  it is byte for byte the riscos-unixlib release's module.
- The riscos-mesa devkit 20.3.5-10 (was 20.3.5-9). Its six examples are
  relinked by `make check-devkit`.

## 1.1

- Toolchain: UnixLib 5.0.2 (was 5.0.1). Programs built with
  `-D_FILE_OFFSET_BITS=64` can use files up to 4GB-1; nothing changes for
  others (docs/RISCOS-RULES.md, rule 8). New toolchain tarball.
- The riscos-mesa devkit 20.3.5-9 (EGL hardware overlays, a scaled render
  size): `make devkit` installs it by checksum (`devkit/DEVKIT`), and
  `make check-devkit` (also run by `make check`) checks its libraries are
  VFPv3 and builds its six examples through every check.
- `riscos.mk`: `RISCOS_DEVKIT`, `DEVKIT_CFLAGS`, `DEVKIT_LDFLAGS`.
- The checks self-test covers the large-file calls.

## 1.0

The first release.

- Toolchain: GCCSDK GCC 10.2.0 (`arm-riscos-gnueabihf`), binutils 2.30,
  UnixLib 5.0.1 (riscos-unixlib), elf2aif with the >32 MB fix, and
  qemu-arm-aligntrap (QEMU 8.2.2 with the alignment-trap patch). Built from
  source by `make toolchain`, or unpacked from the checksummed release
  tarball by `make prebuilt`. The toolchain can be moved anywhere
  (`RISCOS_TOOLCHAIN`).
- Checks: stack probes, FPU level, UnixLib consistency, unaligned casts,
  NEON alignment; a self-test for each.
- Fake RISC OS (`fake/`), QEMU (`qemu/`) and Unicorn (`emu/`) test layers.
- `examples/hello`: build, checks, AIF, zip with filetypes, a Fake RISC OS
  test and a QEMU test.
