# Build script for MatCont's 7 MEX/oct kernels (limit-cycle boundary-value
# problem Jacobians). Run automatically by `pkg install` (which calls `make`
# with its default target here), and also usable directly during
# development.
#
# Deliberately unconventional placement: these sources live in
# ../inst/LimitCycle/ (alongside their .m callers, exactly where they've
# always lived in this codebase) rather than being duplicated/moved into
# this directory - this Makefile just orchestrates compiling them in place.
# `pkg install`'s own default post-build step (copying src/*.oct into the
# installed inst/ root) is intentionally not relied on here; every output
# file is built directly where it needs to end up, both for `pkg install`
# and for a plain development checkout - see inst/init.m's own equivalent
# (but conditional, compile-if-missing) logic for the same 7 files.
#
#     https://octave.org/doc/latest/Creating-Packages.html

SRCDIR = ../inst/LimitCycle

all:
	$(MKOCTFILE) -o $(SRCDIR)/BVP_LC_jac    $(SRCDIR)/BVP_LC_jac.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_PD_jac    $(SRCDIR)/BVP_PD_jac.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_BPC_jacC  $(SRCDIR)/BVP_BPC_jacC.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_BPC_jacCC $(SRCDIR)/BVP_BPC_jacCC.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_LPC_jac   $(SRCDIR)/BVP_LPC_jac.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_NS_jac    $(SRCDIR)/BVP_NS_jac.c
	$(MKOCTFILE) -o $(SRCDIR)/BVP_LCX_jac   $(SRCDIR)/BVP_LCX_jac.c

clean:
	rm -f $(SRCDIR)/*.oct $(SRCDIR)/*.o
