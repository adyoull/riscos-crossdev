# Include from a port's Makefile for the toolchain, flags and tools:
#
#   RCD_DIR := path/to/riscos-crossdev
#   include $(RCD_DIR)/riscos.mk
#
# Make's version of env.sh. Override any of these on the command line.
# (Immediate assignments: MAKEFILE_LIST changes as more files are included.)
ifndef RCD_DIR
RCD_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
endif
ifndef RISCOS_TOOLCHAIN
RISCOS_TOOLCHAIN := $(RCD_DIR)/toolchain/env
endif
ifndef RISCOS_DEVKIT
RISCOS_DEVKIT := $(RCD_DIR)/devkit/env
endif
FPU ?= vfpv3
RISCOS_HOST := arm-riscos-gnueabihf
RO_BIN := $(RISCOS_TOOLCHAIN)/bin
RO_CC := $(RO_BIN)/$(RISCOS_HOST)-gcc
RO_CXX := $(RO_BIN)/$(RISCOS_HOST)-g++
RO_AR := $(RO_BIN)/$(RISCOS_HOST)-ar
RO_STRIP := $(RO_BIN)/$(RISCOS_HOST)-strip
ELF2AIF := $(RO_BIN)/elf2aif
QEMU_ALIGNTRAP := $(RO_BIN)/qemu-arm-aligntrap

# -fstack-clash-protection is required (ARMEABISupport's stack guard page);
# see docs/RISCOS-RULES.md for why each flag is here.
RISCOS_CFLAGS ?= -O2 -mfpu=$(FPU) -mfloat-abi=hard -fstack-clash-protection
RISCOS_LDFLAGS ?= -static

# Mixed programs (test, 1.11; docs/MIXED.md): UnixLib linked in, the
# program's other libraries shared through !SharedLibs.
#   library:  $(RO_CC) $(RISCOS_SO_CFLAGS) -c x.c
#             $(RO_CC) $(RISCOS_SO_LDFLAGS) -Wl,-soname,libx.so.1 -o libx.so x.o $(RISCOS_SO_LIBS)
#   program:  $(RO_CC) $(RISCOS_CFLAGS) main.c $(RISCOS_MIXED_LDFLAGS) -L. -lx
# A library built for fully shared programs (GCCSDK's) needs the shared
# UnixLib: ship the stand-ins from RISCOS_MIXED_STUBS in the app's lib
# directory (checks/check-mixed-package.sh says which). -rpath-link lets ld
# find them when it links the program.
RISCOS_MIXED_STUBS ?= $(RISCOS_TOOLCHAIN)/$(RISCOS_HOST)/lib/mixed-stubs
# With UnixLib 5.0.3.13 and later (riscos-crossdev 1.15), -u keeps
# __errno_location in every mixed program, so -rdynamic exports it: shared
# libraries (riscos-mesa's !MesaLibs) look it up, weakly, to use each
# thread's own errno on MWC worker cores. 1.14's UnixLib has no
# __errno_location, so it isn't added there.
RISCOS_ERRNO_LOCATION := $(shell grep -q __errno_location $(RISCOS_TOOLCHAIN)/$(RISCOS_HOST)/include/errno.h 2>/dev/null && echo -Wl,-u,__errno_location)
RISCOS_MIXED_LDFLAGS ?= -rdynamic -Wl,-rpath-link=$(RISCOS_MIXED_STUBS) $(RISCOS_ERRNO_LOCATION)
RISCOS_SO_CFLAGS ?= $(RISCOS_CFLAGS) -fPIC
# -Bsymbolic-functions (1.15-mwc3): RISC OS's loader (ld-riscos) runs a
# library's constructors and destructors before it relocates them against
# symbols, so a global (exported) one never ran; with this they are
# relative, and run (found by the Octave port; checks/check-shared-lib.sh
# reports a library that has them). A library's calls to its own
# functions also go direct, and the program can't replace them.
RISCOS_SO_LDFLAGS ?= -shared -nodefaultlibs -Wl,-Bsymbolic-functions
RISCOS_SO_LIBS ?= -lgcc
# A shared library from a static archive built -fPIC (riscos-gtk's way: no
# libtool needed). Arguments: the .so, its SONAME, the archive, and the
# libraries it uses (-L/-l, or .so files); --as-needed keeps only those it
# calls in its NEEDED list.
#   $(call RISCOS_SO_FROM_A,out/libx.so,libx.so.1,out/libx.a,-Lout -ly)
RISCOS_SO_FROM_A = $(RO_CC) $(RISCOS_SO_LDFLAGS) -Wl,-soname,$(2) -o $(1) \
  -Wl,--whole-archive $(3) -Wl,--no-whole-archive -Wl,--as-needed $(4) -Wl,--no-as-needed $(RISCOS_SO_LIBS)

# The riscos-mesa devkit (make devkit): add these to compile and link lines,
# e.g. $(RO_CC) $(RISCOS_CFLAGS) $(DEVKIT_CFLAGS) x.c $(RISCOS_LDFLAGS)
#      $(DEVKIT_LDFLAGS) -lEGL -lOSMesa -lstdc++ -lz -lm   (devkit README)
DEVKIT_CFLAGS := -I$(RISCOS_DEVKIT)/include
DEVKIT_LDFLAGS := -L$(RISCOS_DEVKIT)/lib
# pkg-config for the devkit's libraries (never the host's), e.g.
#   $(shell $(RISCOS_PKG_CONFIG) --cflags --libs --static sdl2)
RISCOS_PKG_CONFIG := PKG_CONFIG_LIBDIR=$(RISCOS_DEVKIT)/lib/pkgconfig PKG_CONFIG_PATH= pkg-config

ROZIP := python3 $(RCD_DIR)/package/rozip.py
PNG2SPRITE := python3 $(RCD_DIR)/package/png2sprite.py
CHECK_ALL := $(RCD_DIR)/checks/check-all.sh
CHECK_UNALIGNED := $(RCD_DIR)/checks/check-unaligned.sh
ALIGNTRAP := $(RCD_DIR)/qemu/aligntrap.sh

# The same code for arm-linux, to run under qemu-arm-aligntrap:
# -mno-unaligned-access makes GCC generate what it would for RISC OS;
# -no-pie keeps the program's code where qemu/aligntrap.sh expects it.
LINUXARM_CC ?= arm-linux-gnueabihf-gcc
LINUXARM_CFLAGS ?= -O2 -g -mcpu=cortex-a8 -mfpu=vfpv3 -mfloat-abi=hard \
  -mno-unaligned-access -fstack-clash-protection -no-pie

include $(RCD_DIR)/fake/fake.mk

# Check that the toolchain is there before using it. (Not the default goal:
# the first target in the Makefile that includes this one still is.)
_rcd_default_goal := $(.DEFAULT_GOAL)
riscos-toolchain-present:
	@test -x $(RO_CC) || { echo "No toolchain in $(RISCOS_TOOLCHAIN): run 'make prebuilt' or 'make toolchain' in $(RCD_DIR)" >&2; exit 1; }
.PHONY: riscos-toolchain-present
.DEFAULT_GOAL := $(_rcd_default_goal)
