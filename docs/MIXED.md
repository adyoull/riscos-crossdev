# Mixed programs: UnixLib linked in, other libraries shared

New in 1.11, with UnixLib 5.0.3.7. Ordinary static programs are built
exactly as before.

A crossdev program is normally static: UnixLib, libstdc++ and every other
library are linked into it. A *mixed* program still has UnixLib, libstdc++
and libgcc linked in. Its other libraries, though, are shared libraries
(`.so`), which RISC OS loads when the program starts, using !SharedLibs
(SOManager and `ld-riscos/so/2`). Programs that use the same library then
share one copy of its code in memory.

**Tested:**

- on RISC OS on Linux (in QEMU, and on the owner's own machine) with
  `MixTest`: C and C++, threads, signals, and exceptions between a
  program and a library;
- on RISC OS 5 directly, on a Raspberry Pi 4, with riscos-gtk's mixed
  Geany and L3afpad. Both used one copy of GTK's 26 libraries (20 MB), the
  same as Geany alone, and ran alongside Iris, which uses !SharedLibs
  too.

## Building

With `riscos.mk`:

```make
# A library: position-independent, and with no UnixLib of its own.
$(RO_CC) $(RISCOS_SO_CFLAGS) -c -o greet.o greet.c
$(RO_CC) $(RISCOS_SO_LDFLAGS) -Wl,-soname,libgreet.so.1 -o libgreet.so greet.o $(RISCOS_SO_LIBS)

# The program: -rdynamic instead of -static.
$(RO_CC) $(RISCOS_CFLAGS) -o prog main.c $(RISCOS_MIXED_LDFLAGS) -L. -lgreet

# A library from a static archive built with -fPIC (no libtool needed):
# the .so, its SONAME, the archive, and the libraries it uses.
$(call RISCOS_SO_FROM_A,libx.so,libx.so.1,libx.a,-L. -lgreet)
```

| Variable | Value | What it does |
|---|---|---|
| `RISCOS_SO_CFLAGS` | `$(RISCOS_CFLAGS) -fPIC` | Library code that every program can share |
| `RISCOS_SO_LDFLAGS` | `-shared -nodefaultlibs -Wl,-Bsymbolic-functions` | A shared library, with no UnixLib, libstdc++ or libgcc of its own (1.11 had `-nostdlib`; `-Bsymbolic-functions` from 1.15-mwc3, so its global constructors run) |
| `RISCOS_SO_LIBS` | `-lgcc` | libgcc's helpers, private to the library (C++ libraries need its unwinder) |
| `RISCOS_MIXED_LDFLAGS` | `-rdynamic -Wl,-rpath-link=$(RISCOS_MIXED_STUBS)` | Link the program dynamically, with UnixLib still linked in |
| `RISCOS_MIXED_STUBS` | the toolchain's `mixed-stubs` | Stand-ins for GCCSDK-built libraries (below) |
| `RISCOS_SO_FROM_A` | a `$(call …)` | A shared library from a static archive: `--whole-archive`, and `--as-needed` for the libraries it uses |

- **What `-rdynamic` does:** with this toolchain it leaves the link
  dynamic (every other link gets `-static`).
  - UnixLib, libstdc++ and libgcc still come from the static libraries;
    there are no shared ones.
  - The program exports their functions, so its libraries use the
    program's malloc, printf and so on: one UnixLib, one heap.
  - `ld-riscos/so/2` becomes the program's interpreter.
  - `crtmixed.o` is linked in, so C++ exceptions can pass between a
    library and the program.
  - **All of UnixLib is linked in** and exported (from 1.12), not only the
    parts the program and its libraries use. A newer library pack can then
    use any UnixLib function without the program being relinked. It costs
    about 750 KB per program: set the `WimpSlot` to match.
    - `-no-whole-unixlib` on the link turns it off for one program (only
      what's used is linked in, as in 1.11).
    - As on Linux, the loader looks in the program first, so a library
      that exports its own copy of a UnixLib function (a private
      `strcspn`, say) gets UnixLib's instead. `check-shared-lib.sh` warns
      about it; make the library's copy hidden (`static`, or
      `-fvisibility=hidden`). riscos-gtk's `!GTKLibs` 3.24.52-20 and
      riscos-mesa's `!MesaLibs` 20.3.5-19j have none.
  - libstdc++ is linked in too, even into a C program, as `g++` does: a
    library may be C++ (riscos-gtk's harfbuzz is). Only what the libraries
    use is linked in.
- **`-pthread` works** as on Linux (`_REENTRANT`, and an empty
  `libpthread`: UnixLib has the threads). Threaded programs ship the
  PThreadTicker module, static or mixed.
- **A `-rdynamic` link needs at least one shared library on the line.**
  Without one, binutils 2.30's ld crashes ("ld terminated with signal 11").
- **Watch for builds that already pass `-rdynamic`** (some configure
  scripts and CMake's `ENABLE_EXPORTS` do). They now make a dynamic
  program. `checks/check-static.sh` says so: "dynamically linked but needs
  no shared library: drop -rdynamic".
- **Shared libraries must be ARM code.** `-fPIC` code can't be built as
  Thumb-2 (`-mthumb`): the assembler stops with "cannot represent
  T32_OFFSET_IMM relocation", because RISC OS's scheme for finding a
  library's data patches an ARM instruction when the library loads, and
  has no Thumb-2 form. ARM is this compiler's default; don't add `-mthumb`
  to a library. An application that must be Thumb-2 throughout can't
  be a shared library.
- **A library's global constructors and destructors** (an exported function
  marked `__attribute__((constructor))` or `destructor`) didn't run before
  1.15-mwc3. RISC OS's loader (ld-riscos, in !SharedLibs) runs a library's
  `.init_array` and `.fini_array` before it applies the relocations
  against symbols, and a global one's entry is such a relocation
  (`R_ARM_ABS32`). Static ones, and C++'s static objects, are
  `R_ARM_RELATIVE` and always ran. From 1.15-mwc3 `RISCOS_SO_LDFLAGS` has
  `-Wl,-Bsymbolic-functions`, which makes them relative too, and
  `checks/check-shared-lib.sh` reports a library that still has them
  (found by the Octave port, with OpenBLAS's `gotoblas_init`). A side
  effect: the library's calls to its own functions go straight to them,
  and the program can't replace them.
- **Fortran and OpenMP (1.15-mwc3):** a mixed program that uses a Fortran
  or OpenMP library links with `gfortran` (or adds `-lgfortran`) and
  `-fopenmp`, so libgfortran and libgomp are in the program, and
  `riscos-mixed-exports` gives the names the library needs. A library
  built for fully shared programs that needs `libgfortran.so.5` or
  `libgomp.so.1` gets a stand-in, as for libstdc++.
- **`dlopen` and `dlsym` (1.15-mwc4):** link the program with `-ldl`
  (the toolchain's `libdl.a`). In a mixed program it looks names up in what
  ld-riscos loaded, as on Linux: `dlsym (dlopen (NULL, 0), "name")` and
  `dlsym (RTLD_DEFAULT, "name")` search the program (its names are there
  because it's linked `-rdynamic`), then each library in load order;
  `dlopen ("libfoo.so.1", 0)` returns that library if it's already loaded
  (by its SONAME, or the name it was loaded by; a path such as
  `/App/lib/libfoo.so.1` matches by its last part), and `dlsym` on that
  handle searches it alone; `RTLD_NEXT` and `dladdr` work. `dlopen
  ("libc.so")`, and the same for `libm`, `libpthread`, `libdl`, `librt`
  and `libutil` with or without a version, gives the program's handle as
  `dlopen (NULL)` does, since UnixLib is part of the program (1.16; JNA
  opens `libc.so`). It can't load a library
  that isn't loaded yet: link the program with it instead, so it is a
  `NEEDED` library. In a static program `dlopen` fails, as before (asked
  for by the Octave port: `gsvd` looks up LAPACK's `dggsvd3_` this way).
- **Don't link a library with `libunixlib.a`.** `-nodefaultlibs` keeps UnixLib
  out of it; with two copies there would be two heaps.
  `checks/check-shared-lib.sh` catches this, and libraries that aren't
  position-independent.
- **`-nodefaultlibs`, not `-nostdlib`.** Both leave out UnixLib, libstdc++
  and libgcc. `-nostdlib` also leaves out the start files
  (`crtbeginS.o` and the rest), and with them `__dso_handle`: a C++
  library with static objects then fails to link ("undefined reference to
  `__dso_handle`"). With `-nodefaultlibs` each library's static objects
  are built when it loads and destroyed, in order, when the program exits
  (tested on RISC OS on Linux). Found by riscos-mesa.
- **Libraries from big archives:**
  - `--whole-archive` (in `RISCOS_SO_FROM_A`) fails with "multiple
    definition" if the archive holds the same object twice, as meson's
    overlapping internal libraries can make it. A static link never
    notices. Extract each distinct member once and link the objects
    (riscos-mesa's `tools/ar-unique.py` does this).
  - Code compiled with `-ffunction-sections -fdata-sections` that exports
    only its API shrinks a lot with `-Wl,--gc-sections` (riscos-mesa's
    libOSMesa: 17 MB to 7.6 MB unstripped).
  - A shared SDL holds all of SDL, including `SDL_LoadObject`'s `dlopen`,
    which a static link only pulled in when used. Link the program with
    `-ldl` (the toolchain's stub) to satisfy it.
- **Strip the libraries you ship** with `--strip-unneeded`. Unstripped,
  their symbol tables name the build machine's directories. Stripped ones
  still link.

## Checking

- `checks/check-all.sh PROGRAM` (the unstripped ELF) accepts a mixed
  program: "OK: … is mixed: UnixLib linked in; shared: libgreet.so.1".
- `checks/check-shared-lib.sh LIBRARY.so` checks each library:
  - it has a SONAME;
  - it doesn't need a shared UnixLib, libstdc++, libgcc_s or libm;
  - it has no text relocations;
  - it doesn't define UnixLib's own functions.

- `checks/check-mixed-package.sh PROGRAM LIBDIR` checks a package: every
  library the program needs, directly or through another library, is in
  LIBDIR (as `libX.so.N` or `libX.so.N,e1f`) and passes
  `check-shared-lib.sh` (or is a stand-in, below), and every name the
  libraries need is defined. `examples/mixed` runs it before zipping.

### One UnixLib, always

A mixed program's UnixLib is the one linked into it. Its libraries must
not bring their own: a second UnixLib would have its own heap, file table
and signal handlers.

**Libraries built for fully shared programs** (GCCSDK's, as in
!SharedLibs) need `libunixlib.so.5`, and C++ ones `libstdc++.so.6`,
`libgcc_s.so.1` and `libm.so.1`. A mixed program can still use them, with its own UnixLib:

- The toolchain has **stand-ins** under those names, in
  `$(RISCOS_MIXED_STUBS)` (`arm-riscos-gnueabihf/lib/mixed-stubs`). They
  are empty libraries.
- Put the ones needed in the app's `lib` directory, like its other
  libraries (`lib.libunixlib/so/5`). The loader looks there first, so it
  loads the stand-in, and the library's calls go to the program's UnixLib,
  which the program exports. `-rdynamic` links in whatever UnixLib
  functions the libraries use, as well as the program's own.
- **C++ libraries** ask for libstdc++'s names with versions
  (`operator new@GLIBCXX_3.4`). Link the program with
  `$(shell riscos-mixed-exports LIBS)` (the toolchain's `bin`): it lists
  every name those libraries need, so the static libstdc++, libgcc and
  UnixLib parts they use are linked in and exported. The loader matches
  them by name.

  ```make
  $(RO_CXX) $(RISCOS_CFLAGS) -o prog main.o $(RISCOS_MIXED_LDFLAGS) \
      $(shell riscos-mixed-exports libfoo.so) -L. -lfoo
  ```
- They're used only by the programs whose `LD_LIBRARY_PATH` has them.
  Other programs, fully shared ones
  included, still get the real shared UnixLib from !SharedLibs: SOManager
  tells libraries apart by their full path, not their name.
- Nothing needs renaming: the program's UnixLib is linked in, so it has no
  file or SONAME of its own.

Three checks keep it to one UnixLib:

1. **Building a library:** `check-shared-lib.sh` refuses one that needs a
   shared UnixLib or defines UnixLib's functions. With `--stand-ins` it
   accepts one that needs only the four above.
2. **Packaging:** `check-mixed-package.sh` follows every library the
   program needs, says which stand-ins to copy in, and checks that the
   program or a library defines every name the libraries need.
3. **Running:** `crtmixed.o` looks at every library the loader has loaded,
   before `main`:
   - if one is a real shared UnixLib, libstdc++ or libgcc_s (a stand-in was
     missing, so the one in !SharedLibs was found), the program stops with
     a message naming it;
   - from 1.12, if a library needs a name that neither the program nor a
     library defines, the program stops with a message naming the library
     and the name (an error box in the desktop). Without this, ld-riscos
     would only find out when that code first ran, and end the program
     there with a message to stderr that a desktop program doesn't show.

Keep every library the program needs in the directories on its
`LD_LIBRARY_PATH` (below): a library missing there would be looked for in
!SharedLibs.

Tested on RISC OS on Linux (QEMU, NativeSupport 0.33):

- a C library linked against `libunixlib.so.5` runs in a mixed program
  with the stand-in, using the program's `qsort`, `strtol`, `getpid`,
  `malloc` and `snprintf`; with a real `libunixlib.so.5` in its place, the
  program stops with the message;
- a C++ library built as GCCSDK builds them (shared libstdc++, UnixLib,
  libgcc_s, libm) runs in a mixed program with the stand-ins and
  `riscos-mixed-exports`: strings, vectors, sorting, an exception caught
  inside it, and exceptions it throws caught by the program;
- **all at once**, each in its own task window: a static program, a mixed
  one, a fully shared one (the real `libunixlib.so.5` from
  !SharedLibs.lib.armeabihf) and the mixed C++ one, all with a thread, for
  40 seconds. All finished correctly.

### Updating a library pack

A program exports only what it was linked with. So a new version of a
pack mustn't need anything from the program that the old version didn't,
or programs linked against the old version stop (at start-up, saying
which library needs which name). riscos-mesa found this when a new libEGL
needed `strcspn`.

- **New UnixLib functions** are fine for programs linked by 1.12 or later,
  which export the whole of UnixLib. Programs linked by 1.11.x must be
  relinked.
- **Anything else** (libstdc++, libgcc, the program's own names) needs
  every program relinked. For a compatible update, give the library its
  own copy instead (hidden), or make it a new SONAME.
- **`checks/check-pack-imports.sh`** checks it. Save each release's lists
  with `--save LISTDIR PACKDIR`; then `check-pack-imports.sh LISTDIR
  PACKDIR` on the next version says what each library newly needs, with a
  NOTE for UnixLib names and WRONG for the rest.

**Hidden symbols:** a library built with `-fvisibility=hidden` (GLib is)
exports only what is marked for export. A variable the program sets in a
library, such as GLib's `g_riscos_spawn_hooks`, needs
`__attribute__((visibility("default")))`.

## Packaging

`examples/mixed` builds `!MixHello`; copy it to start.

- **The program:** it stays an ELF file (filetype &E1F), stripped. It isn't
  converted with `elf2aif`. !SharedLibs runs it (`Alias$@RunType_E1F`).
- **The libraries** go under their SONAME, such as `lib.libgreet/so/1`
  (`libgreet.so.1,e1f` on Linux), in one of two places:
  - **in the app's own directory,** for libraries only it uses
    (`!MixHello.lib`);
  - **in a library pack in `!Boot.Resources`,** for libraries several apps
    share, as riscos-gtk's `!GTKLibs` holds GTK's 26. Its `!Boot` sets
    `GTKLibs$Path`; each app's `!Run` boots it if it hasn't been.
- **Only one copy of each file is shared.** SOManager loads each library
  file once and shares it between every program that uses that file. Two
  apps each with their own copy of a library load it twice. So libraries
  meant to be shared go in one pack, used by every app.
- **Not in !SharedLibs.lib.** GCCSDK's own packages there use the same
  SONAMEs (`libz.so.1`, `libpng16.so.16`, `libglib-2.0.so.0`…) for
  programs built against the shared UnixLib.
- **`!Run` tells the loader where they are.** The variable is named after
  the program's leaf name, or after the app (without the `!`) when the
  program is `!RunImage`:

  ```
  Set MixHelloLibs$Path <MixHello$Dir>.lib.
  Set mixhello$LD$Env "LD_LIBRARY_PATH=/MixHelloLibs:"
  WimpSlot -min 2048K -max 2048K
  Run <MixHello$Dir>.mixhello
  ```

- **Several directories are separated by `;`**, in the order they're
  searched: the app's own first, then each pack.

  ```
  Set myprog$LD$Env "LD_LIBRARY_PATH=/MyProgLibs:;/GTKLibs:;/MesaLibs:"
  ```

  - riscos-mesa tested this on RISC OS on Linux. Separated by `:` alone
    (`/MesaX:/MesaY:`), not even the first directory is searched.
  - Don't make one path variable name both directories (`Both$Path X:,Y:`):
    SOManager would register the libraries as `Both:…`, and they wouldn't
    be shared with programs that use the pack's own name.
- **Set a `WimpSlot` big enough for the program** before `Run`, as for an
  Absolute file. The slot holds the program; UnixLib's heap is in a
  dynamic area, and the libraries are in SOManager's. Started from the
  Filer without one, a big program stops with "Wimpslot not big enough to
  run ELF program" (riscos-mesa's tests use 16000K). The whole of UnixLib
  is in the program (from 1.12), so allow about 1 MB for it beyond the
  program's own code; `!MixHello` uses 2048K.

  riscos-gtk's `!Geany` uses its pack like this (from its `!Run`, which
  runs on RISC OS 5 and RISC OS on Linux):

  ```
  If "<SharedLibs$Dir>" = "" Then IfThere Boot:Resources.!SharedLibs.!Boot Then Run Boot:Resources.!SharedLibs.!Boot
  If "<GTKLibs$Dir>" = "" Then IfThere Boot:Resources.!GTKLibs.!Boot Then Run Boot:Resources.!GTKLibs.!Boot
  Unset Geany$SO2
  IfThere SharedLibs:lib.ld-riscos-eabihf/so Then Set Geany$SO2 1
  If "<Geany$SO2>" = "" Then Error The !SharedLibs booted has no ld-riscos/so/2: Geany needs a newer one (GCCSDK 8 or later) in !Boot.Resources.
  If "<GTKLibs$Dir>" = "" Then Error Geany needs !GTKLibs in !Boot.Resources
  WimpSlot -min 10654K -max 10654K
  Set geany$LD$Env "LD_LIBRARY_PATH=/GTKLibs:"
  Run <Geany$Dir>.geany %*0
  ```
- **Check the package** with every directory, in order:
  `checks/check-mixed-package.sh PROGRAM APPLIBDIR PACKDIR`.

- **What users need:**
  - SharedUnixLibrary 1.16 or later;
  - ARMEABISupport (1.05 and 1.08 both tested);
  - a **!SharedLibs that has `ld-riscos/so/2`** (GCCSDK 8 or later; Iris
    ships one), in `!Boot.Resources`. riscos.info's SharedLibs 4.0 package
    has only the older `ld-riscos/so/1` and won't run these programs.
    `!Run` can check for it, as `!Geany`'s does above;
  - any library pack the app uses.
- **On RISC OS on Linux,** use NativeSupport 0.33 or later. Older versions
  abort after any program removes a dynamic area.

## Not done yet

- **CMake:** `cmake/riscos.cmake` links every program `-static`, so mixed
  programs need Make (or configure) for now.
- **`-Wl,--as-needed` for the program** isn't in `RISCOS_MIXED_LDFLAGS`. A
  program then names only the libraries it calls itself, and the loader
  finds the rest through them. It hasn't been tried with SOManager, and
  ld 2.30 crashes on an `-rdynamic` link left with no shared library. Add
  it yourself if you need it, and test.

## The devkit

The riscos-mesa devkit's libraries in `lib/` are static (`.a`): a mixed
program can link them in, as a static one does.

riscos-mesa is adding shared builds of them, from its test build
20.3.5-19c: libOSMesa, libEGL, libGLU, libglut, libSDL2 and libopenal as
`.so` files in the devkit's `lib/shared`, and as `!MesaLibs`, a library
pack for `!Boot.Resources`. They haven't run on RISC OS yet; until a
release has them, link the devkit's libraries in.
