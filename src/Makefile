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
# --mex is required: these 7 .c sources use the legacy MATLAB mexFunction()
# entry point (confirmed: none define DEFUN_DLD), and mkoctfile only wires
# a mexFunction-based source up to be callable by name when told it's
# building a MEX file. Without --mex, mkoctfile compiles the .oct with no
# error, exist() even reports it as present, but feval()/direct calls fail
# with "function ... not found" - confirmed by direct testing (compiling
# the same source with vs. without --mex; without it, calling the result
# never reaches the C code at all - with it, calling with the wrong number
# of arguments correctly reaches the C code and segfaults there instead,
# proving dispatch-by-name only works with --mex). This previously made
# every LimitCycle continuation (fold/branch-point/etc. tracking, the
# second worked example in README.md) fail on any `pkg install`-based
# install, though not on a plain git checkout, since inst/init.m's own
# separate compile-if-missing fallback already used Octave's `mex` command
# (which implies --mex) rather than raw mkoctfile.
#
#     https://octave.org/doc/latest/Creating-Packages.html

SRCDIR = ../inst/LimitCycle

all:
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_LC_jac.mex    $(SRCDIR)/BVP_LC_jac.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_PD_jac.mex    $(SRCDIR)/BVP_PD_jac.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_BPC_jacC.mex  $(SRCDIR)/BVP_BPC_jacC.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_BPC_jacCC.mex $(SRCDIR)/BVP_BPC_jacCC.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_LPC_jac.mex   $(SRCDIR)/BVP_LPC_jac.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_NS_jac.mex    $(SRCDIR)/BVP_NS_jac.c
	$(MKOCTFILE) --mex -o $(SRCDIR)/BVP_LCX_jac.mex   $(SRCDIR)/BVP_LCX_jac.c

clean:
	rm -f $(SRCDIR)/*.oct $(SRCDIR)/*.mex $(SRCDIR)/*.o
